package com.fleetms.rag.service;

import java.io.InputStream;
import java.util.ArrayList;
import java.util.List;
import org.apache.tika.metadata.Metadata;
import org.apache.tika.metadata.TikaCoreProperties;
import org.apache.tika.Tika;
import org.springframework.stereotype.Component;

/** 使用 Tika 提取文档文本，并按中文段落切片。 */
@Component
public class DocumentParser {
    private static final int MAX_CHARS = 2_000_000;
    private final Tika tika = new Tika();

    public String parse(InputStream input, String fileName) {
        try {
            Metadata metadata = new Metadata();
            metadata.set(TikaCoreProperties.RESOURCE_NAME_KEY, fileName);
            String text = tika.parseToString(input, metadata, MAX_CHARS);
            return text == null ? "" : text.replace("\r\n", "\n").replace('\r', '\n');
        } catch (Exception ex) {
            throw new IllegalArgumentException("文档解析失败：" + ex.getMessage(), ex);
        }
    }

    public List<String> slice(String text, int chunkSize, int overlap) {
        int size = Math.max(200, Math.min(4000, chunkSize <= 0 ? 800 : chunkSize));
        int lap = Math.max(0, Math.min(overlap, size / 2));
        List<String> chunks = new ArrayList<>();
        if (text == null || text.isBlank()) return chunks;

        StringBuilder buffer = new StringBuilder();
        for (String raw : text.split("\n")) {
            String line = raw.trim();
            if (line.isEmpty()) {
                if (buffer.length() > 0) flush(buffer, size, lap, chunks);
                continue;
            }
            while (line.length() > size) {
                if (buffer.length() > 0) flush(buffer, size, lap, chunks);
                chunks.add(line.substring(0, size));
                line = line.substring(size - lap);
            }
            if (buffer.length() + line.length() + 1 > size) {
                flush(buffer, size, lap, chunks);
            }
            if (buffer.length() > 0) buffer.append('\n');
            buffer.append(line);
        }
        if (buffer.length() > 0) {
            if (chunks.isEmpty() && !buffer.toString().isBlank()) {
                chunks.add(buffer.toString().trim());
            } else {
                flush(buffer, size, lap, chunks);
            }
        }
        return chunks;
    }

    private void flush(StringBuilder buffer, int size, int lap, List<String> chunks) {
        String content = buffer.toString().trim();
        buffer.setLength(0);
        if (content.isEmpty()) return;
        if (lap > 0 && content.length() > lap) {
            buffer.append(content.substring(content.length() - lap));
        }
        if (chunks.isEmpty() && content.length() < 50) {
            buffer.append(content);
        } else if (chunks.isEmpty() || content.length() >= 50) {
            chunks.add(content);
        } else {
            int prev = chunks.size() - 1;
            chunks.set(prev, chunks.get(prev) + "\n" + content);
        }
    }
}
