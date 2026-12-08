    location WEBPATH {
        proxy_pass              http://HOST:PORT;
        proxy_http_version      1.1;
        proxy_buffering         off;
        proxy_read_timeout      1h;
        client_max_body_size    0;
        proxy_request_buffering off;
        proxy_set_header        Host $host;
        proxy_set_header        X-Real-IP $remote_addr;
        proxy_set_header        X-Forwarded-For $remote_addr;
    }