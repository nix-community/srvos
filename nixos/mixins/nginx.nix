{
  config,
  options,
  lib,
  ...
}:
{

  networking.firewall.allowedTCPPorts = [
    443
    80
  ];

  services.nginx = {
    enable = true;

    statusPage = lib.mkDefault true;
    recommendedBrotliSettings = lib.mkDefault true;
    recommendedGzipSettings = lib.mkDefault true;
    recommendedOptimisation = lib.mkDefault true;
    recommendedProxySettings = lib.mkDefault true;
    recommendedTlsSettings = lib.mkDefault true;

    # Nginx sends all the access logs to /var/log/nginx/access.log by default.
    # instead of going to the journal!
    commonHttpConfig = "access_log syslog:server=unix:/dev/log;";

    resolver.addresses =
      let
        isIPv6 = addr: builtins.match ".*:.*:.*" addr != null;
        escapeIPv6 = addr: if isIPv6 addr then "[${addr}]" else addr;
        cloudflare = [
          "1.1.1.1"
          "2606:4700:4700::1111"
        ];
        resolvers =
          if config.networking.nameservers == [ ] then cloudflare else config.networking.nameservers;
      in
      map escapeIPv6 resolvers;
  }
  // lib.optionalAttrs (options.services.nginx ? checkConfig) {
    checkConfig.skips = [
      # https://gixy.io/plugins/resolver_external
      "resolver_external"
      # nixpkgs defaults
      # https://github.com/NixOS/nixpkgs/blob/b403de131b5c9ee52e5c722be89b78cda866d7be/nixos/modules/services/web-servers/nginx/default.nix#L1452
      "default_server_flag"
      "try_files_is_evil_too"
      "proxy_buffering_off"
      "ssl_ecdh_curve"
    ];
  };
}
