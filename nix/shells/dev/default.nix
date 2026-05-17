{
  # Snowfall Lib provides a customized `lib` instance with access to your flake's library
  # as well as the libraries available from your flake's inputs.
  # You also have access to your flake's inputs.

  # The namespace used for your flake, defaulting to "internal" if not set.

  # All other arguments come from NixPkgs. You can use `pkgs` to pull shells or helpers
  # programmatically or you may add the named attributes as arguments here.
  pkgs,
  mkShell,
  ...
}:

mkShell {
  packages = with pkgs; [
    exiftool
    gimp
    zola

    # Local dev: secrets vault (OpenBao) + OIDC provider (Dex)
    openbao
    dex
  ];

  shellHook = ''
        export BAO_ADDR="''${BAO_ADDR:-http://127.0.0.1:8200}"
        if [ ! -f .dev/dex.yaml ]; then
          mkdir -p .dev
          cat > .dev/dex.yaml.tmp <<'DEX_EOF'
    issuer: http://127.0.0.1:5556/dex
    storage:
      type: memory
    web:
      http: 127.0.0.1:5556
    staticClients:
      - id: dev-client
        redirectURIs:
          - http://127.0.0.1:8080/callback
        name: Dev Client
        secret: dev-secret
    enablePasswordDB: true
    staticPasswords:
      - email: admin@example.com
        hash: "$2a$10$2b2cU8CPhOTaGrs1HRQuAueS7JTT5ZHsHSzYiFPm1leZck7Mc8T4W"
        username: admin
        userID: 08a8684b-db88-4b73-90a9-3cd1661f5466
    DEX_EOF
          mv .dev/dex.yaml.tmp .dev/dex.yaml
        fi
        echo "Dev secrets: bao server -dev  (OpenBao on :8200)"
        echo "Dev auth:    dex serve .dev/dex.yaml  (Dex OIDC on :5556)"
  '';
}
