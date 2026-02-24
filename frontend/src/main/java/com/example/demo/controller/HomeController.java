package com.example.demo.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.client.RestClientException;
import org.springframework.http.ResponseEntity;
import java.util.HashMap;
import java.util.Map;
import java.util.logging.Logger;

@Controller
public class HomeController {
    private static final Logger logger = Logger.getLogger(HomeController.class.getName());
    
    @GetMapping("/")
    public String index() {
        return "forward:/index.html";
    }
}

@RestController
class AnalysisController {
    private static final Logger logger = Logger.getLogger(AnalysisController.class.getName());
    private static final String BACKEND_URL = "http://localhost:8000";
    private final RestTemplate restTemplate = new RestTemplate();
    
    @PostMapping("/api/analyze")
    public ResponseEntity<?> analyzeUrl(@RequestBody Map<String, String> request) {
        String url = request.get("url");
        
        if (url == null || url.trim().isEmpty()) {
            return ResponseEntity.badRequest()
                .body(new HashMap<String, String>() {{
                    put("error", "URL cannot be empty");
                }});
        }
        
        if (!url.startsWith("http://") && !url.startsWith("https://")) {
            return ResponseEntity.badRequest()
                .body(new HashMap<String, String>() {{
                    put("error", "URL must start with http:// or https://");
                }});
        }
        
        try {
            logger.info("Forwarding analysis request to backend for: " + url);
            
            Map<String, String> body = new HashMap<>();
            body.put("url", url);
            
            ResponseEntity<Map> response = restTemplate.postForEntity(
                BACKEND_URL + "/analyze_url",
                body,
                Map.class
            );
            
            logger.info("Backend analysis completed: " + response.getStatusCode());
            return response;
        } catch (RestClientException e) {
            logger.severe("Backend connection error: " + e.getMessage());
            return ResponseEntity.status(503)
                .body(new HashMap<String, String>() {{
                    put("error", "Backend service unavailable. Is it running on port 8000?");
                    put("details", e.getMessage());
                }});
        } catch (Exception e) {
            logger.severe("Analysis error: " + e.getMessage());
            return ResponseEntity.status(500)
                .body(new HashMap<String, String>() {{
                    put("error", "An error occurred during analysis");
                    put("details", e.getMessage());
                }});
        }
    }
}
