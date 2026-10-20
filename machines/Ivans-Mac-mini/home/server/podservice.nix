{ config, pkgs, ... }:

let
  storagePath = config.flags.externalStoragePath;

  dataDir = "${storagePath}/.podservice";
  audioDir = "${dataDir}/audio";
  metadataDir = "${dataDir}/metadata";
  thumbnailsDir = "${dataDir}/thumbnails";
  dbDir = "${dataDir}/db";

  rabbitmqDir = "${storagePath}/.rabbitmq";
  amqpPort = 5672;
  managementPort = 15672;

  rabbitmqConfig = pkgs.writeText "rabbitmq.conf" ''
    listeners.tcp.default = 127.0.0.1:${toString amqpPort}
    management.tcp.ip = 127.0.0.1
    management.tcp.port = ${toString managementPort}
  '';

  rabbitmqPlugins = pkgs.writeText "rabbitmq-enabled-plugins" ''
    [rabbitmq_management].
  '';

  configFile = pkgs.writeText "podservice-config.yaml" (
    builtins.toJSON {
      server = {
        port = 8083;
        host = config.inventory.machineBindAddress;
        base_url = "https://podservice.@EXTERNAL_DOMAIN@";
      };
      podcast = {
        title = "My YouTube Podcast";
        description = "YouTube videos converted to podcast episodes";
        author = "Podservice";
        language = "en-us";
        category = "Technology";
      };
      storage = {
        data_dir = dataDir;
        audio_dir = audioDir;
        metadata_dir = metadataDir;
        thumbnails_dir = thumbnailsDir;
        s3 = {
          enabled = true;
          endpoint_url = "@S3_ENDPOINT_URL@";
          bucket = "@S3_BUCKET@";
          region = "auto";
          public_base_url = "https://@S3_PUBLIC_HOST@";
          prefix = "@S3_PREFIX@";
          access_key_id_file = config.sops.secrets.podservice-s3-access-key-id.path;
          secret_access_key_file = config.sops.secrets.podservice-s3-secret-access-key.path;
        };
      };
      rabbitmq = {
        host = "127.0.0.1";
        port = amqpPort;
        management_port = managementPort;
        username = "guest";
        virtual_host = "/";
        exchange = "podservice.commands";
        queue = "podservice.downloads";
        routing_key = "download.requested";
        retry_delays = [
          30
          300
          1800
        ];
        reconnect_delay = 5;
      };
      kafka.enabled = false;
      log_level = "INFO";
    }
  );
in
{
  sops.secrets = {
    podservice-s3-endpoint-url.key = "podservice/s3/endpointUrl";
    podservice-s3-bucket.key = "podservice/s3/bucket";
    podservice-s3-public-host.key = "podservice/s3/publicHost";
    podservice-s3-prefix.key = "podservice/s3/prefix";
    podservice-s3-access-key-id.key = "podservice/s3/accessKeyId";
    podservice-s3-secret-access-key.key = "podservice/s3/secretAccessKey";
  };

  local.launchd.services.rabbitmq = {
    enable = true;
    waitForPath = storagePath;
    dataDir = rabbitmqDir;
    extraDirs = [ "${rabbitmqDir}/log" ];
    command = "${pkgs.rabbitmq-server}/sbin/rabbitmq-server";
    environment = {
      # Short node name avoids depending on the LAN hostname resolving.
      RABBITMQ_NODENAME = "rabbit@localhost";
      RABBITMQ_MNESIA_BASE = rabbitmqDir;
      RABBITMQ_LOG_BASE = "${rabbitmqDir}/log";
      RABBITMQ_CONFIG_FILE = "${rabbitmqConfig}";
      RABBITMQ_ENABLED_PLUGINS_FILE = "${rabbitmqPlugins}";
      # epmd and Erlang distribution bind all interfaces unless told otherwise.
      ERL_EPMD_ADDRESS = "127.0.0.1";
      RABBITMQ_SERVER_ADDITIONAL_ERL_ARGS = "-kernel inet_dist_use_interface {127,0,0,1}";
    };
  };

  local.launchd.services.podservice = {
    enable = true;
    waitForPath = storagePath;
    waitForSecrets = true;
    inherit dataDir;
    extraDirs = [
      audioDir
      metadataDir
      thumbnailsDir
      dbDir
    ];
    preStart = ''
      EXTERNAL_DOMAIN=$(cat ${config.sops.secrets.external-domain.path})
      S3_ENDPOINT_URL=$(cat ${config.sops.secrets.podservice-s3-endpoint-url.path})
      S3_BUCKET=$(cat ${config.sops.secrets.podservice-s3-bucket.path})
      S3_PUBLIC_HOST=$(cat ${config.sops.secrets.podservice-s3-public-host.path})
      S3_PREFIX=$(cat ${config.sops.secrets.podservice-s3-prefix.path})
      ${pkgs.gnused}/bin/sed \
        -e "s|@EXTERNAL_DOMAIN@|$EXTERNAL_DOMAIN|g" \
        -e "s|@S3_ENDPOINT_URL@|$S3_ENDPOINT_URL|g" \
        -e "s|@S3_BUCKET@|$S3_BUCKET|g" \
        -e "s|@S3_PUBLIC_HOST@|$S3_PUBLIC_HOST|g" \
        -e "s|@S3_PREFIX@|$S3_PREFIX|g" \
        ${configFile} > ${dataDir}/config.yaml
    '';
    command = "${pkgs.podservice}/bin/podservice serve --config=${dataDir}/config.yaml";
    environment = {
      # brew ffmpeg: nixpkgs ffmpeg fails under launchd on macOS.
      PATH = "/opt/homebrew/bin:${pkgs.coreutils}/bin:/usr/bin:/bin";
    };
  };
}
