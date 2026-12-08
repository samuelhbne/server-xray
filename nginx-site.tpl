server {
    listen                  QPORT quic;
    listen                  [::]:QPORT quic;
    listen                  NGPORT ssl NGPROTOCOL;
    listen                  [::]:NGPORT ssl NGPROTOCOL;
    http2                   on;
    server_name             NGDOMAIN;
    ssl_certificate         CERTFILE;
    ssl_certificate_key     PRVKEYFILE;
    ssl_protocols           TLSv1.2 TLSv1.3;
    ssl_ciphers             HIGH:!aNULL:!MD5;
    add_header              Alt-Svc 'h3=":QPORT"; ma=86400';
    proxy_set_header        X-Real-IP $client_addr;
    proxy_set_header        X-Forwarded-For $client_addr;

    client_header_timeout   1071906480m;
    keepalive_timeout       1071906480m;

    access_log  /var/log/nginx/access.log  main;

    location / {
        return 403;
    }

    #XLOCATION_TAG
}
