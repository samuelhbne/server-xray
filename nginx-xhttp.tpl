    location WEBPATH {
        client_max_body_size 0;
        client_body_timeout  5m;
        grpc_read_timeout    5m;
        grpc_send_timeout    5m;
        grpc_pass            grpc://HOST:PORT;
        grpc_set_header      Host $host;
        grpc_set_header      X-Real-IP $remote_addr;
        grpc_set_header      X-Forwarded-For $proxy_add_x_forwarded_for;
    }