package com.fleetms.rag.service;

import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.fleetms.rag.client.OpenAiEmbeddingClient;
import com.fleetms.rag.entity.Document;
import com.fleetms.rag.entity.DocumentChunk;
import com.fleetms.rag.entity.KnowledgeBase;
import com.fleetms.rag.mapper.DocumentChunkMapper;
import com.fleetms.rag.mapper.DocumentMapper;
import com.fleetms.rag.mapper.KnowledgeBaseMapper;
import com.fleetms.storage.StorageService;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;

/** 异步文档索引：解析 → 切片 → 向量化 → 写入 Milvus。 */
@Service
public class DocumentIndexService {
    private final DocumentMapper documents;
    private final DocumentChunkMapper chunks;
    private final KnowledgeBaseMapper knowledgeBases;
    private final StorageService storage;
    private final DocumentParser parser;
    private final OpenAiEmbeddingClient embeddingClient;
    private final MilvusVectorStore vectorStore;

    public DocumentIndexService(DocumentMapper documents, DocumentChunkMapper chunks,
                                KnowledgeBaseMapper knowledgeBases, StorageService storage,
                                DocumentParser parser, OpenAiEmbeddingClient embeddingClient,
                                MilvusVectorStore vectorStore) {
        this.documents = documents;
        this.chunks = chunks;
        this.knowledgeBases = knowledgeBases;
        this.storage = storage;
        this.parser = parser;
        this.embeddingClient = embeddingClient;
        this.vectorStore = vectorStore;
    }

    @Async("ragIndexExecutor")
    public void index(String orgId, String kbId, String documentId) {
        Document doc = documents.selectById(documentId);
        if (doc == null || !orgId.equals(doc.getOrganizationId())) return;
        KnowledgeBase kb = knowledgeBases.selectById(kbId);
        if (kb == null || !orgId.equals(kb.getOrganizationId())) return;
        try {
            doc.setStatus("processing");
            doc.setErrorMessage(null);
            documents.updateById(doc);

            String text;
            try (InputStream in = storage.open(orgId, doc.getFileKey())) {
                text = parser.parse(in, doc.getFileName());
            }
            List<String> parts = parser.slice(text, kb.getChunkSize(), kb.getChunkOverlap());
            chunks.delete(Wrappers.<DocumentChunk>lambdaQuery()
                    .eq(DocumentChunk::getOrganizationId, orgId)
                    .eq(DocumentChunk::getDocumentId, documentId));
            vectorStore.deleteDocument(orgId, kbId, documentId);

            if (parts.isEmpty()) {
                doc.setChunkCount(0);
                doc.setStatus("indexed");
                documents.updateById(doc);
                return;
            }

            List<float[]> vectors = embeddingClient.embed(parts);
            List<MilvusVectorStore.ChunkVector> payload = new ArrayList<>(parts.size());
            for (int i = 0; i < parts.size(); i++) {
                DocumentChunk chunk = new DocumentChunk();
                chunk.setId(UUID.randomUUID().toString());
                chunk.setOrganizationId(orgId);
                chunk.setKnowledgeBaseId(kbId);
                chunk.setDocumentId(documentId);
                chunk.setChunkIndex(i);
                chunk.setContent(parts.get(i));
                chunks.insert(chunk);
                payload.add(new MilvusVectorStore.ChunkVector(chunk.getId(), i, parts.get(i), vectors.get(i)));
            }
            vectorStore.upsert(orgId, kbId, documentId, payload);
            doc.setChunkCount(parts.size());
            doc.setStatus("indexed");
            doc.setErrorMessage(null);
        } catch (Exception ex) {
            doc.setStatus("failed");
            String msg = ex.getMessage() == null ? ex.getClass().getSimpleName() : ex.getMessage();
            doc.setErrorMessage(msg.length() > 2000 ? msg.substring(0, 2000) : msg);
        }
        documents.updateById(doc);
    }
}
