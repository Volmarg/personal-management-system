#!/bin/bash
## Call example: ./private/deploy.bash -h 'demo' -s 'path-relative-to-root/file,path-relative-to-root/file-2'
## ./private/deploy.bash -h 'pi' -s 'docker/php-fpm/php.ini'

CONTAINER_NAME='pms-php-fpm'

HOST_PI="192.168.0.38";
HOST_DEMO='private-host-hetzner';

USED_HOST='';
DIR='';
RSYNC_EXTRA_EXCLUDE='';

while getopts ":s:h:" opt; do
  case $opt in
    s) FILES_PATHS="$OPTARG"
        for path in $(echo "$FILES_PATHS" | tr ',' ' '); do
            RSYNC_EXTRA_EXCLUDE+="--exclude $path ";
        done
    ;;
    h)
      if [ "$OPTARG" == "pi" ]; then
        DIR="/home/volmarg/Partitions/Apps/pms/personal-management-system";
        USED_HOST="$HOST_PI";
      fi;

      if [ "$OPTARG" == "demo" ]; then
        DIR="/var/www/pms/personal-management-system";
        USED_HOST="$HOST_DEMO";
      fi;
    ;;
    \?) echo "Invalid option -$OPTARG" >&2
    exit 1
    ;;
  esac
done

if [[ -z "$USED_HOST" || -z "$DIR" ]]; then
  printf "Invalid target host, got '$1'"
  exit 1;
fi;

RSYNC_COMMAND="";
RSYNC_COMMAND+="rsync -h -v -r -P -t "
RSYNC_COMMAND+="--exclude .git "
RSYNC_COMMAND+="--exclude .idea "
RSYNC_COMMAND+="--exclude config/packages/config/encryption.yaml "
RSYNC_COMMAND+="--exclude .env "
RSYNC_COMMAND+="--exclude var "
RSYNC_COMMAND+="$RSYNC_EXTRA_EXCLUDE"
RSYNC_COMMAND+="--exclude public/upload "
RSYNC_COMMAND+="--stats "
RSYNC_COMMAND+="--delete "
RSYNC_COMMAND+="./ "$USED_HOST:$DIR""

$RSYNC_COMMAND;

ssh "$USED_HOST" "sudo chgrp www-data $DIR -R"
ssh "$USED_HOST" "sudo chmod 775 $DIR -R"

ssh "$USED_HOST" "sudo chmod 775 $DIR -R"

ssh "$USED_HOST" "docker exec $CONTAINER_NAME composer dump-autoload"
ssh "$USED_HOST" "docker exec $CONTAINER_NAME bin/console cache:clear"
ssh "$USED_HOST" "docker exec $CONTAINER_NAME bin/console cache:warmup"

ssh "$USED_HOST" "docker exec $CONTAINER_NAME cachetool.phar opcache:reset"
ssh "$USED_HOST" "docker exec $CONTAINER_NAME cachetool.phar apcu:cache:clear"