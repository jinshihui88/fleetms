package com.fleetms.rag;

import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.fleetms.common.ApiException;
import com.fleetms.common.ApiResponse;
import com.fleetms.common.TenantContext;
import com.fleetms.rag.config.RagProperties;
import com.fleetms.rag.entity.Document;
import com.fleetms.rag.entity.DocumentChunk;
import com.fleetms.rag.entity.KnowledgeBase;
import com.fleetms.rag.entity.QaMessage;
import com.fleetms.rag.entity.QaSession;
import com.fleetms.rag.mapper.DocumentChunkMapper;
import com.fleetms.rag.mapper.DocumentMapper;
import com.fleetms.rag.mapper.KnowledgeBaseMapper;
import com.fleetms.rag.mapper.QaMessageMapper;
import com.fleetms.rag.mapper.QaSessionMapper;
import com.fleetms.rag.service.DocumentIndexService;
import com.fleetms.rag.service.MilvusVectorStore;
import com.fleetms.rag.service.RagChatService;
import com.fleetms.storage.StorageService;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

/** RAG 知识库接口。 */
@RestController
@RequestMapping("/api/v1/rag")
public class RagController {
    private final KnowledgeBaseMapper knowledgeBases;
    private final DocumentMapper documents;
    private final DocumentChunkMapper chunks;
    private final QaSessionMapper sessions;
    private final QaMessageMapper messages;
    private final StorageService storage;
    private final DocumentIndexService indexService;
    private final RagChatService chatService;
    private final MilvusVectorStore vectorStore;
    private final RagProperties props;

    public RagController(KnowledgeBaseMapper knowledgeBases, DocumentMapper documents,
                         DocumentChunkMapper chunks, QaSessionMapper sessions, QaMessageMapper messages,
                         StorageService storage, DocumentIndexService indexService,
                         RagChatService chatService, MilvusVectorStore vectorStore, RagProperties props) {
        this.knowledgeBases = knowledgeBases;
        this.documents = documents;
        this.chunks = chunks;
        this.sessions = sessions;
        this.messages = messages;
        this.storage = storage;
        this.indexService = indexService;
        this.chatService = chatService;
        this.vectorStore = vectorStore;
        this.props = props;
    }

    @GetMapping("/status")
    public ApiResponse<Map<String, Object>> status() {
        requireOrg();
        return ApiResponse.ok(chatService.status(), "状态已获取。");
    }

    @GetMapping("/knowledge-bases")
    public ApiResponse<List<KnowledgeBase>> listKnowledgeBases() {
        String orgId = requireOrg();
        return ApiResponse.ok(knowledgeBases.selectList(Wrappers.<KnowledgeBase>lambdaQuery()
                .eq(KnowledgeBase::getOrganizationId, orgId)
                .isNull(KnowledgeBase::getArchivedAt)
                .orderByDesc(KnowledgeBase::getInsertedAt)), "知识库列表已获取。");
    }

    @PostMapping("/knowledge-bases")
    public ApiResponse<KnowledgeBase> createKnowledgeBase(@RequestBody Map<String, Object> body) {
        String orgId = requireOrg();
        String name = str(body.get("name")).trim();
        if (name.isEmpty()) throw new ApiException(HttpStatus.BAD_REQUEST, "知识库名称不能为空。");
        int chunkSize = intValue(body.get("chunkSize"), 800);
        int chunkOverlap = intValue(body.get("chunkOverlap"), 100);
        if (chunkSize < 200 || chunkSize > 4000) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "切片长度需在 200~4000 之间。");
        }
        if (chunkOverlap < 0 || chunkOverlap >= chunkSize / 2) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "切片重叠需小于切片长度的一半。");
        }
        KnowledgeBase kb = new KnowledgeBase();
        kb.setId(UUID.randomUUID().toString());
        kb.setOrganizationId(orgId);
        kb.setName(name.length() > 255 ? name.substring(0, 255) : name);
        kb.setDescription(str(body.get("description")));
        kb.setEmbeddingModel(props.getEmbedding().getModel());
        kb.setEmbeddingDimension(props.getEmbedding().getDimension());
        kb.setChunkSize(chunkSize);
        kb.setChunkOverlap(chunkOverlap);
        kb.setStatus("active");
        kb.setCreatedBy(TenantContext.userId());
        kb.setInsertedAt(LocalDateTime.now());
        kb.setUpdatedAt(LocalDateTime.now());
        knowledgeBases.insert(kb);
        return ApiResponse.ok(kb, "知识库已创建。");
    }

    @GetMapping("/knowledge-bases/{id}")
    public ApiResponse<KnowledgeBase> getKnowledgeBase(@PathVariable String id) {
        return ApiResponse.ok(requireKnowledgeBase(id), "知识库已获取。");
    }

    @PatchMapping("/knowledge-bases/{id}")
    public ApiResponse<KnowledgeBase> updateKnowledgeBase(@PathVariable String id,
                                                          @RequestBody Map<String, Object> body) {
        KnowledgeBase kb = requireKnowledgeBase(id);
        if (body.containsKey("name")) {
            String name = str(body.get("name")).trim();
            if (name.isEmpty()) throw new ApiException(HttpStatus.BAD_REQUEST, "知识库名称不能为空。");
            kb.setName(name.length() > 255 ? name.substring(0, 255) : name);
        }
        if (body.containsKey("description")) kb.setDescription(str(body.get("description")));
        if (body.containsKey("chunkSize")) {
            int size = intValue(body.get("chunkSize"), kb.getChunkSize());
            if (size < 200 || size > 4000) throw new ApiException(HttpStatus.BAD_REQUEST, "切片长度需在 200~4000 之间。");
            kb.setChunkSize(size);
        }
        if (body.containsKey("chunkOverlap")) {
            int overlap = intValue(body.get("chunkOverlap"), kb.getChunkOverlap());
            if (overlap < 0 || overlap >= kb.getChunkSize() / 2) {
                throw new ApiException(HttpStatus.BAD_REQUEST, "切片重叠需小于切片长度的一半。");
            }
            kb.setChunkOverlap(overlap);
        }
        kb.setUpdatedAt(LocalDateTime.now());
        knowledgeBases.updateById(kb);
        return ApiResponse.ok(kb, "知识库已更新。");
    }

    @DeleteMapping("/knowledge-bases/{id}")
    public ApiResponse<Void> deleteKnowledgeBase(@PathVariable String id) {
        KnowledgeBase kb = requireKnowledgeBase(id);
        String orgId = kb.getOrganizationId();
        vectorStore.deleteKnowledgeBase(orgId, id);
        chunks.delete(Wrappers.<DocumentChunk>lambdaQuery()
                .eq(DocumentChunk::getOrganizationId, orgId)
                .eq(DocumentChunk::getKnowledgeBaseId, id));
        documents.delete(Wrappers.<Document>lambdaQuery()
                .eq(Document::getOrganizationId, orgId)
                .eq(Document::getKnowledgeBaseId, id));
        kb.setArchivedAt(LocalDateTime.now());
        kb.setStatus("archived");
        knowledgeBases.updateById(kb);
        return ApiResponse.ok(null, "知识库已删除。");
    }

    @GetMapping("/knowledge-bases/{id}/documents")
    public ApiResponse<List<Document>> listDocuments(@PathVariable String id) {
        KnowledgeBase kb = requireKnowledgeBase(id);
        return ApiResponse.ok(documents.selectList(Wrappers.<Document>lambdaQuery()
                .eq(Document::getOrganizationId, kb.getOrganizationId())
                .eq(Document::getKnowledgeBaseId, id)
                .isNull(Document::getArchivedAt)
                .orderByDesc(Document::getInsertedAt)), "文档列表已获取。");
    }

    @PostMapping("/knowledge-bases/{id}/documents")
    public ApiResponse<Document> uploadDocument(@PathVariable String id,
                                                @RequestParam("file") MultipartFile file) {
        KnowledgeBase kb = requireKnowledgeBase(id);
        if (file == null || file.isEmpty()) throw new ApiException(HttpStatus.BAD_REQUEST, "上传文件为空。");
        String original = file.getOriginalFilename() == null ? "document" : file.getOriginalFilename();
        Map<String, Object> stored = storage.store(file);
        Document doc = new Document();
        doc.setId(UUID.randomUUID().toString());
        doc.setOrganizationId(kb.getOrganizationId());
        doc.setKnowledgeBaseId(id);
        doc.setFileName(original.length() > 255 ? original.substring(original.length() - 255) : original);
        doc.setFileKey(String.valueOf(stored.get("key")));
        doc.setMimeType(file.getContentType());
        doc.setFileSize(file.getSize());
        doc.setStatus("pending");
        doc.setChunkCount(0);
        doc.setUploadedBy(TenantContext.userId());
        doc.setInsertedAt(LocalDateTime.now());
        doc.setUpdatedAt(LocalDateTime.now());
        documents.insert(doc);
        indexService.index(kb.getOrganizationId(), id, doc.getId());
        return ApiResponse.ok(doc, "文档已上传，正在后台建立索引。");
    }

    @GetMapping("/documents/{id}")
    public ApiResponse<Document> getDocument(@PathVariable String id) {
        return ApiResponse.ok(requireDocument(id), "文档状态已获取。");
    }

    @PostMapping("/documents/{id}/reindex")
    public ApiResponse<Document> reindexDocument(@PathVariable String id) {
        Document doc = requireDocument(id);
        doc.setStatus("pending");
        doc.setErrorMessage(null);
        documents.updateById(doc);
        indexService.index(doc.getOrganizationId(), doc.getKnowledgeBaseId(), id);
        return ApiResponse.ok(doc, "已重新提交索引任务。");
    }

    @DeleteMapping("/documents/{id}")
    public ApiResponse<Void> deleteDocument(@PathVariable String id) {
        Document doc = requireDocument(id);
        String orgId = doc.getOrganizationId();
        vectorStore.deleteDocument(orgId, doc.getKnowledgeBaseId(), id);
        chunks.delete(Wrappers.<DocumentChunk>lambdaQuery()
                .eq(DocumentChunk::getOrganizationId, orgId)
                .eq(DocumentChunk::getDocumentId, id));
        doc.setArchivedAt(LocalDateTime.now());
        doc.setStatus("archived");
        documents.updateById(doc);
        return ApiResponse.ok(null, "文档已删除。");
    }

    @GetMapping("/knowledge-bases/{id}/sessions")
    public ApiResponse<List<QaSession>> listSessions(@PathVariable String id) {
        KnowledgeBase kb = requireKnowledgeBase(id);
        return ApiResponse.ok(sessions.selectList(Wrappers.<QaSession>lambdaQuery()
                .eq(QaSession::getOrganizationId, kb.getOrganizationId())
                .eq(QaSession::getKnowledgeBaseId, id)
                .isNull(QaSession::getArchivedAt)
                .orderByDesc(QaSession::getUpdatedAt)), "会话列表已获取。");
    }

    @GetMapping("/sessions/{id}/messages")
    public ApiResponse<List<QaMessage>> listMessages(@PathVariable String id) {
        String orgId = requireOrg();
        QaSession s = sessions.selectById(id);
        if (s == null || !orgId.equals(s.getOrganizationId())) {
            throw new ApiException(HttpStatus.NOT_FOUND, "会话不存在。");
        }
        return ApiResponse.ok(messages.selectList(Wrappers.<QaMessage>lambdaQuery()
                .eq(QaMessage::getOrganizationId, orgId)
                .eq(QaMessage::getSessionId, id)
                .orderByAsc(QaMessage::getInsertedAt)), "消息列表已获取。");
    }

    @PostMapping("/ask")
    public ApiResponse<Map<String, Object>> ask(@RequestBody Map<String, Object> body) {
        String orgId = requireOrg();
        String kbId = str(body.get("knowledgeBaseId"));
        String sessionId = str(body.get("sessionId"));
        String question = str(body.get("question"));
        return ApiResponse.ok(chatService.ask(orgId, TenantContext.userId(), kbId,
                sessionId.isEmpty() ? null : sessionId, question), "问答完成。");
    }

    private KnowledgeBase requireKnowledgeBase(String id) {
        String orgId = requireOrg();
        KnowledgeBase kb = knowledgeBases.selectById(id);
        if (kb == null || !orgId.equals(kb.getOrganizationId()) || kb.getArchivedAt() != null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "知识库不存在。");
        }
        return kb;
    }

    private Document requireDocument(String id) {
        String orgId = requireOrg();
        Document doc = documents.selectById(id);
        if (doc == null || !orgId.equals(doc.getOrganizationId()) || doc.getArchivedAt() != null) {
            throw new ApiException(HttpStatus.NOT_FOUND, "文档不存在。");
        }
        return doc;
    }

    private String requireOrg() {
        String orgId = TenantContext.orgId();
        if (orgId == null) throw new ApiException(HttpStatus.FORBIDDEN, "缺少组织上下文。");
        return orgId;
    }

    private static String str(Object value) {
        return value == null ? "" : String.valueOf(value);
    }

    private static int intValue(Object value, int fallback) {
        if (value == null) return fallback;
        try { return Integer.parseInt(String.valueOf(value)); } catch (NumberFormatException ex) { return fallback; }
    }
}
