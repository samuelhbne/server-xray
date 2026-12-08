    map $proxy_protocol_addr $client_addr {
        ""       $remote_addr;
        default  $proxy_protocol_addr;
    }