package com.fleetms.rag.service;

import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fleetms.common.ApiException;
import com.fleetms.rag.client.DeepSeekChatClient;
import com.fleetms.rag.client.OpenAiEmbeddingClient;
import com.fleetms.rag.config.RagProperties;
import com.fleetms.rag.entity.Document;
import com.fleetms.rag.entity.KnowledgeBase;
import com.fleetms.rag.entity.QaMessage;
import com.fleetms.rag.entity.QaSession;
import com.fleetms.rag.mapper.DocumentMapper;
import com.fleetms.rag.mapper.KnowledgeBaseMapper;
import com.fleetms.rag.mapper.QaMessageMapper;
import com.fleetms.rag.mapper.QaSessionMapper;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;

/** RAG 检索问答：向量召回 + DeepSeek 生成 + 引用溯源。 */
@Service
public class RagChatService {
    private static final String SYSTEM_PROMPT = """
            你是知识库问答助手。只能依据下面提供的资料回答问题，不得编造资料之外的事实。
            回答时在对应结论后标注引用编号，如 [1]、[2]。
            如果资料不足以回答，直接说明「知识库中未找到相关内容」，不要猜测。
            """;
    private final KnowledgeBaseMapper knowledgeBases;
    private final QaSessionMapper sessions;
    private final QaMessageMapper messages;
    private final DocumentMapper documents;
    private final OpenAiEmbeddingClient embeddingClient;
    private final DeepSeekChatClient chatClient;
    private final MilvusVectorStore vectorStore;
    private final RagProperties props;
    private final ObjectMapper mapper;

    public RagChatService(KnowledgeBaseMapper knowledgeBases, QaSessionMapper sessions,
                          QaMessageMapper messages, DocumentMapper documents,
                          OpenAiEmbeddingClient embeddingClient, DeepSeekChatClient chatClient,
                          MilvusVectorStore vectorStore, RagProperties props, ObjectMapper mapper) {
        this.knowledgeBases = knowledgeBases;
        this.sessions = sessions;
        this.messages = messages;
        this.documents = documents;
        this.embeddingClient = embeddingClient;
        this.chatClient = chatClient;
        this.vectorStore = vectorStore;
        this.props = props;
        this.mapper = mapper;
    }

    public Map<String, Object> ask(String orgId, String userId, String kbId, String sessionId, String question) {
        if (question == null || question.isBlank()) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "问题不能为空。");
        }
        KnowledgeBase kb = knowledgeBases.selectById(kbId);
        if (kb == null || !orgId.equals(kb.getOrganizationId())) {
            throw new ApiException(HttpStatus.NOT_FOUND, "知识库不存在。");
        }
        QaSession session = resolveSession(orgId, userId, kbId, sessionId, question);

        float[] qv = embeddingClient.embed(List.of(question.trim())).get(0);
        List<MilvusVectorStore.Hit> hits = vectorStore.search(orgId, kbId, qv, props.getRetrieval().getTopK())
                .stream().filter(h -> h.score() >= props.getRetrieval().getMinScore()).toList();

        String answer;
        List<Map<String, Object>> citations = new ArrayList<>();
        if (hits.isEmpty()) {
            answer = "知识库中未找到相关内容。";
        } else {
            Map<String, String> names = fileNames(hits, orgId);
            StringBuilder context = new StringBuilder();
            for (int i = 0; i < hits.size(); i++) {
                MilvusVectorStore.Hit h = hits.get(i);
                context.append('[').append(i + 1).append("] ")
                        .append(names.getOrDefault(h.documentId(), h.documentId()))
                        .append('\n').append(h.content()).append("\n\n");
                Map<String, Object> cite = new LinkedHashMap<>();
                cite.put("index", i + 1);
                cite.put("chunkId", h.chunkId());
                cite.put("documentId", h.documentId());
                cite.put("fileName", names.getOrDefault(h.documentId(), h.documentId()));
                cite.put("score", h.score());
                cite.put("content", h.content().length() > 300 ? h.content().substring(0, 300) : h.content());
                citations.add(cite);
            }
            List<Map<String, String>> history = recentHistory(orgId, session.getId());
            answer = chatClient.chat(SYSTEM_PROMPT, context + "问题：" + question.trim(), history);
        }

        saveMessage(orgId, session.getId(), "user", question.trim(), null);
        saveMessage(orgId, session.getId(), "assistant", answer, citations);
        session.setUpdatedAt(LocalDateTime.now());
        sessions.updateById(session);

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("sessionId", session.getId());
        result.put("answer", answer);
        result.put("citations", citations);
        return result;
    }

    private QaSession resolveSession(String orgId, String userId, String kbId, String sessionId, String question) {
        if (sessionId != null && !sessionId.isBlank()) {
            QaSession s = sessions.selectById(sessionId);
            if (s == null || !orgId.equals(s.getOrganizationId()) || !kbId.equals(s.getKnowledgeBaseId())) {
                throw new ApiException(HttpStatus.NOT_FOUND, "问答会话不存在。");
            }
            return s;
        }
        QaSession s = new QaSession();
        s.setId(UUID.randomUUID().toString());
        s.setOrganizationId(orgId);
        s.setKnowledgeBaseId(kbId);
        s.setUserId(userId);
        s.setTitle(question.length() > 80 ? question.substring(0, 80) : question);
        s.setInsertedAt(LocalDateTime.now());
        s.setUpdatedAt(LocalDateTime.now());
        sessions.insert(s);
        return s;
    }

    private List<Map<String, String>> recentHistory(String orgId, String sessionId) {
        List<QaMessage> list = messages.selectList(Wrappers.<QaMessage>lambdaQuery()
                .eq(QaMessage::getOrganizationId, orgId)
                .eq(QaMessage::getSessionId, sessionId)
                .orderByDesc(QaMessage::getInsertedAt)
                .last("LIMIT 6"));
        List<Map<String, String>> out = new ArrayList<>();
        for (int i = list.size() - 1; i >= 0; i--) {
            QaMessage m = list.get(i);
            out.add(Map.of("role", m.getRole(), "content", m.getContent()));
        }
        return out;
    }

    private void saveMessage(String orgId, String sessionId, String role, String content,
                             List<Map<String, Object>> citations) {
        try {
            QaMessage m = new QaMessage();
            m.setId(UUID.randomUUID().toString());
            m.setOrganizationId(orgId);
            m.setSessionId(sessionId);
            m.setRole(role);
            m.setContent(content);
            m.setCitations(citations == null ? null : mapper.writeValueAsString(citations));
            m.setInsertedAt(LocalDateTime.now());
            messages.insert(m);
        } catch (Exception ex) {
            throw new ApiException(HttpStatus.INTERNAL_SERVER_ERROR, "保存问答记录失败。");
        }
    }

    private Map<String, String> fileNames(List<MilvusVectorStore.Hit> hits, String orgId) {
        List<String> ids = hits.stream().map(MilvusVectorStore.Hit::documentId).distinct().toList();
        Map<String, String> names = new LinkedHashMap<>();
        for (Document d : documents.selectBatchIds(ids)) {
            if (orgId.equals(d.getOrganizationId())) names.put(d.getId(), d.getFileName());
        }
        return names;
    }

    public Map<String, Object> status() {
        Map<String, Object> info = new LinkedHashMap<>();
        info.put("milvus", vectorStore.ping());
        info.put("embeddingConfigured", props.getEmbedding().getApiKey() != null
                && !props.getEmbedding().getApiKey().isBlank());
        info.put("deepseekConfigured", props.getDeepseek().getApiKey() != null
                && !props.getDeepseek().getApiKey().isBlank());
        info.put("embeddingModel", props.getEmbedding().getModel());
        info.put("embeddingDimension", props.getEmbedding().getDimension());
        info.put("chatModel", props.getDeepseek().getModel());
        return info;
    }
}
