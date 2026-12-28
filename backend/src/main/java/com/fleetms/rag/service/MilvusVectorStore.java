package com.fleetms.rag.service;

import com.fleetms.common.ApiException;
import com.fleetms.rag.config.RagProperties;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import io.milvus.v2.client.ConnectConfig;
import io.milvus.v2.client.MilvusClientV2;
import io.milvus.v2.common.DataType;
import io.milvus.v2.common.IndexParam;
import io.milvus.v2.service.collection.request.CreateCollectionReq;
import io.milvus.v2.service.collection.request.HasCollectionReq;
import io.milvus.v2.service.collection.request.LoadCollectionReq;
import io.milvus.v2.service.index.request.CreateIndexReq;
import io.milvus.v2.service.vector.request.DeleteReq;
import io.milvus.v2.service.vector.request.InsertReq;
import io.milvus.v2.service.vector.request.SearchReq;
import io.milvus.v2.service.vector.request.data.FloatVec;
import io.milvus.v2.service.vector.response.SearchResp;
import jakarta.annotation.PreDestroy;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;

/** Milvus 向量存储：按组织分区键隔离，检索强制带组织过滤。 */
@Service
public class MilvusVectorStore {
    private final RagProperties props;
    private volatile MilvusClientV2 client;
    private volatile boolean ready;

    public MilvusVectorStore(RagProperties props) {
        this.props = props;
    }

    private synchronized MilvusClientV2 client() {
        if (client == null) {
            RagProperties.Milvus cfg = props.getMilvus();
            ConnectConfig.ConnectConfigBuilder builder = ConnectConfig.builder().uri(cfg.getUri());
            if (cfg.getToken() != null && !cfg.getToken().isBlank()) builder.token(cfg.getToken());
            client = new MilvusClientV2(builder.build());
        }
        return client;
    }

    private synchronized void ensureCollection() {
        if (ready) return;
        MilvusClientV2 c = client();
        String name = props.getMilvus().getCollection();
        Boolean exists = c.hasCollection(HasCollectionReq.builder().collectionName(name).build());
        if (!Boolean.TRUE.equals(exists)) {
            CreateCollectionReq.CollectionSchema schema = CreateCollectionReq.CollectionSchema.builder()
                    .fieldSchemaList(List.of(
                            CreateCollectionReq.FieldSchema.builder().name("chunk_id").dataType(DataType.VarChar)
                                    .maxLength(64).isPrimaryKey(true).autoID(false).build(),
                            CreateCollectionReq.FieldSchema.builder().name("organization_id").dataType(DataType.VarChar)
                                    .maxLength(64).isPartitionKey(true).build(),
                            CreateCollectionReq.FieldSchema.builder().name("knowledge_base_id").dataType(DataType.VarChar)
                                    .maxLength(64).build(),
                            CreateCollectionReq.FieldSchema.builder().name("document_id").dataType(DataType.VarChar)
                                    .maxLength(64).build(),
                            CreateCollectionReq.FieldSchema.builder().name("chunk_index").dataType(DataType.Int32).build(),
                            CreateCollectionReq.FieldSchema.builder().name("content").dataType(DataType.VarChar)
                                    .maxLength(8192).build(),
                            CreateCollectionReq.FieldSchema.builder().name("embedding").dataType(DataType.FloatVector)
                                    .dimension(props.getEmbedding().getDimension()).build()))
                    .build();
            c.createCollection(CreateCollectionReq.builder()
                    .collectionName(name)
                    .collectionSchema(schema)
                    .build());
            c.createIndex(CreateIndexReq.builder()
                    .collectionName(name)
                    .indexParams(List.of(IndexParam.builder()
                            .fieldName("embedding")
                            .indexType(IndexParam.IndexType.AUTOINDEX)
                            .metricType(IndexParam.MetricType.COSINE)
                            .build()))
                    .build());
            c.loadCollection(LoadCollectionReq.builder().collectionName(name).build());
        }
        ready = true;
    }

    public void upsert(String orgId, String kbId, String docId, List<ChunkVector> vectors) {
        if (vectors.isEmpty()) return;
        try {
            ensureCollection();
            for (int i = 0; i < vectors.size(); i += 100) {
                List<JsonObject> rows = new ArrayList<>();
                for (ChunkVector v : vectors.subList(i, Math.min(i + 100, vectors.size()))) {
                    JsonObject row = new JsonObject();
                    row.addProperty("chunk_id", v.chunkId());
                    row.addProperty("organization_id", orgId);
                    row.addProperty("knowledge_base_id", kbId);
                    row.addProperty("document_id", docId);
                    row.addProperty("chunk_index", v.chunkIndex());
                    row.addProperty("content", v.content());
                    JsonArray vec = new JsonArray();
                    for (float f : v.embedding()) vec.add(f);
                    row.add("embedding", vec);
                    rows.add(row);
                }
                client().insert(InsertReq.builder()
                        .collectionName(props.getMilvus().getCollection())
                        .data(rows)
                        .build());
            }
        } catch (ApiException ex) {
            throw ex;
        } catch (Exception ex) {
            throw new ApiException(HttpStatus.BAD_GATEWAY, "MILVUS_ERROR", "Milvus 写入失败：" + ex.getMessage());
        }
    }

    public List<Hit> search(String orgId, String kbId, float[] vector, int topK) {
        try {
            ensureCollection();
            String filter = "organization_id == " + quote(orgId) + " and knowledge_base_id == " + quote(kbId);
            SearchResp resp = client().search(SearchReq.builder()
                    .collectionName(props.getMilvus().getCollection())
                    .annsField("embedding")
                    .data(List.of(new FloatVec(vector)))
                    .filter(filter)
                    .topK(topK)
                    .outputFields(List.of("chunk_id", "document_id", "chunk_index", "content", "knowledge_base_id"))
                    .build());
            List<Hit> hits = new ArrayList<>();
            for (List<SearchResp.SearchResult> group : resp.getSearchResults()) {
                for (SearchResp.SearchResult r : group) {
                    Map<String, Object> e = r.getEntity();
                    hits.add(new Hit(
                            str(e.get("chunk_id")),
                            str(e.get("document_id")),
                            e.get("chunk_index") == null ? 0 : ((Number) e.get("chunk_index")).intValue(),
                            str(e.get("content")),
                            r.getScore() == null ? 0.0 : r.getScore().doubleValue()));
                }
            }
            return hits;
        } catch (ApiException ex) {
            throw ex;
        } catch (Exception ex) {
            throw new ApiException(HttpStatus.BAD_GATEWAY, "MILVUS_ERROR", "Milvus 检索失败：" + ex.getMessage());
        }
    }

    public void deleteDocument(String orgId, String kbId, String docId) {
        try {
            ensureCollection();
            String filter = "organization_id == " + quote(orgId)
                    + " and knowledge_base_id == " + quote(kbId)
                    + " and document_id == " + quote(docId);
            client().delete(DeleteReq.builder()
                    .collectionName(props.getMilvus().getCollection())
                    .filter(filter)
                    .build());
        } catch (Exception ex) {
            throw new ApiException(HttpStatus.BAD_GATEWAY, "MILVUS_ERROR", "Milvus 删除失败：" + ex.getMessage());
        }
    }

    public void deleteKnowledgeBase(String orgId, String kbId) {
        try {
            ensureCollection();
            String filter = "organization_id == " + quote(orgId)
                    + " and knowledge_base_id == " + quote(kbId);
            client().delete(DeleteReq.builder()
                    .collectionName(props.getMilvus().getCollection())
                    .filter(filter)
                    .build());
        } catch (Exception ex) {
            throw new ApiException(HttpStatus.BAD_GATEWAY, "MILVUS_ERROR", "Milvus 删除失败：" + ex.getMessage());
        }
    }

    /** 健康检查：能连上并返回集合状态即视为可用。 */
    public boolean ping() {
        try {
            ensureCollection();
            return Boolean.TRUE.equals(client().hasCollection(
                    HasCollectionReq.builder().collectionName(props.getMilvus().getCollection()).build()));
        } catch (Exception ex) {
            return false;
        }
    }

    private static String quote(String value) {
        return "\"" + value.replace("\\", "\\\\").replace("\"", "\\\"") + "\"";
    }

    private static String str(Object value) {
        return value == null ? "" : String.valueOf(value);
    }

    public record ChunkVector(String chunkId, int chunkIndex, String content, float[] embedding) {}
    public record Hit(String chunkId, String documentId, int chunkIndex, String content, double score) {}

    @PreDestroy
    public void close() {
        if (client != null) client.close();
    }
}
