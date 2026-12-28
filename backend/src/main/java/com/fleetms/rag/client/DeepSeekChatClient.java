package com.fleetms.rag.client;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fleetms.common.ApiException;
import com.fleetms.rag.config.RagProperties;
import java.time.Duration;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;

/** DeepSeek OpenAI 兼容对话客户端。 */
@Component
public class DeepSeekChatClient {
    private final RagProperties props;
    private final ObjectMapper mapper;
    private final RestClient client;

    public DeepSeekChatClient(RagProperties props, ObjectMapper mapper) {
        this.props = props;
        this.mapper = mapper;
        RagProperties.DeepSeek cfg = props.getDeepseek();
        SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(Duration.ofSeconds(10));
        factory.setReadTimeout(Duration.ofSeconds(cfg.getTimeoutSeconds()));
        this.client = RestClient.builder()
                .baseUrl(cfg.getBaseUrl().replaceAll("/+$", ""))
                .defaultHeader("Authorization", "Bearer " + cfg.getApiKey())
                .defaultHeader("Content-Type", MediaType.APPLICATION_JSON_VALUE)
                .requestFactory(factory)
                .build();
    }

    public String chat(String systemPrompt, String userPrompt, List<Map<String, String>> history) {
        RagProperties.DeepSeek cfg = props.getDeepseek();
        List<Map<String, String>> messages = new ArrayList<>();
        messages.add(Map.of("role", "system", "content", systemPrompt));
        if (history != null) messages.addAll(history);
        messages.add(Map.of("role", "user", "content", userPrompt));
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("model", cfg.getModel());
        body.put("messages", messages);
        body.put("temperature", cfg.getTemperature());
        body.put("stream", false);
        try {
            String resp = client.post()
                    .uri("/chat/completions")
                    .body(mapper.writeValueAsString(body))
                    .retrieve()
                    .body(String.class);
            JsonNode root = mapper.readTree(resp);
            JsonNode content = root.path("choices").path(0).path("message").path("content");
            if (!content.isTextual()) {
                throw new ApiException(HttpStatus.BAD_GATEWAY, "LLM_ERROR", "DeepSeek 返回内容为空。");
            }
            return content.asText();
        } catch (ApiException ex) {
            throw ex;
        } catch (Exception ex) {
            throw new ApiException(HttpStatus.BAD_GATEWAY, "LLM_UNAVAILABLE",
                    "DeepSeek 调用失败：" + ex.getMessage());
        }
    }
}
