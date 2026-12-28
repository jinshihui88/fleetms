package com.fleetms.rag.client;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fleetms.common.ApiException;
import com.fleetms.rag.config.RagProperties;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;

/** OpenAI 兼容向量化接口客户端。 */
@Component
public class OpenAiEmbeddingClient {
    private final RagProperties props;
    private final ObjectMapper mapper;
    private final RestClient client;

    public OpenAiEmbeddingClient(RagProperties props, ObjectMapper mapper) {
        this.props = props;
        this.mapper = mapper;
        SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(Duration.ofSeconds(10));
        factory.setReadTimeout(Duration.ofSeconds(props.getEmbedding().getTimeoutSeconds()));
        this.client = RestClient.builder()
                .baseUrl(props.getEmbedding().getBaseUrl().replaceAll("/+$", ""))
                .defaultHeader("Authorization", "Bearer " + props.getEmbedding().getApiKey())
                .defaultHeader("Content-Type", MediaType.APPLICATION_JSON_VALUE)
                .requestFactory(factory)
                .build();
    }

    public List<float[]> embed(List<String> texts) {
        if (texts == null || texts.isEmpty()) return List.of();
        List<float[]> result = new ArrayList<>(texts.size());
        for (int i = 0; i < texts.size(); i += 32) {
            List<String> batch = texts.subList(i, Math.min(i + 32, texts.size()));
            result.addAll(embedBatch(batch));
        }
        return result;
    }

    private List<float[]> embedBatch(List<String> batch) {
        RagProperties.Embedding cfg = props.getEmbedding();
        try {
            String body = mapper.writeValueAsString(Map.of(
                    "model", cfg.getModel(),
                    "input", batch));
            String resp = client.post()
                    .uri("/embeddings")
                    .body(body)
                    .retrieve()
                    .body(String.class);
            JsonNode root = mapper.readTree(resp);
            JsonNode data = root.path("data");
            if (!data.isArray() || data.size() != batch.size()) {
                throw new ApiException(HttpStatus.BAD_GATEWAY, "EMBEDDING_ERROR", "向量化服务返回格式异常。");
            }
            List<float[]> vectors = new ArrayList<>(data.size());
            for (JsonNode item : data) {
                JsonNode arr = item.path("embedding");
                if (!arr.isArray()) {
                    throw new ApiException(HttpStatus.BAD_GATEWAY, "EMBEDDING_ERROR", "向量化服务返回缺少 embedding。");
                }
                float[] vec = new float[arr.size()];
                for (int j = 0; j < arr.size(); j++) vec[j] = arr.get(j).floatValue();
                if (vec.length != cfg.getDimension()) {
                    throw new ApiException(HttpStatus.BAD_GATEWAY, "EMBEDDING_DIMENSION_MISMATCH",
                            "向量维度 " + vec.length + " 与配置 " + cfg.getDimension() + " 不一致，请调整 EMBEDDING_DIMENSION 后重建知识库索引。");
                }
                vectors.add(vec);
            }
            return vectors;
        } catch (ApiException ex) {
            throw ex;
        } catch (Exception ex) {
            throw new ApiException(HttpStatus.BAD_GATEWAY, "EMBEDDING_UNAVAILABLE",
                    "向量化服务调用失败：" + ex.getMessage());
        }
    }
}
