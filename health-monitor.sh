#!/bin/bash

set -euo pipefail

if [ $# -ne 2 ];then
	echo "Usage: $0 <process_name><health_url>" >&2
	exit 1
fi

APP_PROCESS="$1"
HEALTH_URL="$2"

mkdir -p logs

LOG_FILE="logs/health_monitor.log"

log() {
	LEVEL="$1"
	MESSAGE="$2"

	TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

	echo "$TIMESTAMP [$LEVEL] $MESSAGE" | tee -a "$LOG_FILE"
}

FAILURE=0

check_process() {
	local process_name="$1"

	if pgrep -x "$process_name" >/dev/null 2>&1;then
		log "INFO" "Process '$process_name' is running"
	else
	   log "ERROR" "Process '$process_name' is not running"
	   FAILURE=1
        fi
}

check_disk() {
	local threshold=80
	local disk_usage

	disk_usage=$(df -P / | awk 'NR==2 {gsub("%","",$5);print $5}')

	if [ $disk_usage -ge "$threshold" ];then
		log "ERROR" "Disk usage is ${disk_usage}% (threshold: ${threshold}%)"
		FAILURE=1
        else
		log "INFO" "Disk usage is ${disk_usage}%"
	fi	
}

check_memory() {
	local threshold=85
	local memory_usage

	memory_usage=$(free -b | awk '/^Mem:/ { printf "%.0f",(($2 - $7)/$2) * 100}')

	if [ "$memory_usage" -ge "$threshold" ];then
		log "ERROR" "Memory usage is  ${memory_usage}% (threshold : ${threshold}%)"
                FAILURE=1
        else
		log "INFO" "Memory usage is ${memory_usage}%"
	fi
}

check_http() {
	local http_code
	
	if http_code=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 5 "$HEALTH_URL");then

		if [ "$http_code" = "200" ];then
			log "INFO" "HTTP health check passed (status: $http_code)"
		else
		   log "ERROR" "HTTP health check failed (status: $http_code)"	
                   FAILURE=1
		fi

	else
	  log "ERROR" "HTTP health check failed (connection error or timeout)"
          FAILURE=1
        fi
}	
log "INFO" "Starting application health monitoring"
log "INFO" "Application process: $APP_PROCESS"
log "INFO" "Health URL: $HEALTH_URL"

check_process "$APP_PROCESS"

check_disk

check_memory

check_http

if [ "$FAILURE" -eq 0 ];then
	log "INFO" "Overall application health: HEALTHY"
	exit 0
else
    log "ERROR" "Overall application health: UNHEALTHY"
    exit 1
fi    
