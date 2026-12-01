#source로 불러와 쓰는 파일이라 exit와 set -e를 넣지 않는다

#로그함수 : 모든 주요단계를 기록을 터미널뿐 아니라 파일에도 남김
log() {
    local line="[$(date "+%Y-%m-%d %H:%M:%S")] [$1] $2"
    if [ -z "$LOG_FILE" ]; then
        echo "[ERROR] LOG_FILE이 비어 있음: 스크립트 시작 부분에서 LOG_FILE을 먼저 정하세요"
        echo "$line"
        return 1
    fi
    echo "$line" | tee -a "$LOG_FILE"
}

#시간 측정 : 걸린 시간(초)를 기록 : 종료시각-시작시각
elapsed_sec() {
    local start=$1
    local end=$(date +%s)
    if ! [[ $start =~ ^[0-9]+$ ]]; then
        echo "[ERROR] 시작 시각이 숫자가 아님: [$start]"
        return 1
    fi
    echo $(( end - start ))
}

#지표 기록: 날짜와 시간에 따른 지표 정보를 logs/metrics.csv에 한 줄씩 추가, 파일이 없을때만 헤더를 작성, 이미 있으면 내용만 추가
record_metric() {
    if [[ "$#" -ne 7 ]]; then
        echo "[ERROR] 인자 개수가 7개가 아닙니다: [$#개] 빈 값은 \"\"으로 표기, 인자 재확인하세요"
        return 1
    fi
    if [ -z "$METRICS_FILE" ]; then
        echo "[ERROR] METRICS_FILE이 비어 있음: 스크립트 시작 부분에서 METRICS_FILE을 먼저 정하세요"
        return 1
    fi
    local run_at="$(date "+%Y-%m-%d %H:%M:%S")"
    #파일이 없거나 크기가 0이면 헤더를 작성, 이미 있으면 내용만 추가
    if [ ! -s "$METRICS_FILE" ]; then
        echo "run_at,task,method,target_db,duration_sec,size_bytes,status,output" >> "$METRICS_FILE"
    fi
    echo "$run_at,$1,$2,$3,$4,$5,$6,$7" >> "$METRICS_FILE"
}

#원본 DB 보호 검사 : 지우거나 바꾸는 작업 직전에, 대상이 원본이면 진행을 멈추게하는 문지기
check_not_protected() {
    local target=$1
    if [ -z "$PROTECTED_DB" ]; then
        echo "[ERROR] 보호대상 변수가 비어 있음: 스크립트 시작 부분에서 PROTECTED_DB를 먼저 정하세요"
        return 1
    fi
    if [ -z "$target" ]; then
        echo "[ERROR] 대상 DB가 비어 있음: check_not_protected 호출 시 인자를 확인하세요"
        return 1
    fi
    if [ "$target" = "$PROTECTED_DB" ]; then
        echo "[ERROR] 원본 DB는 작업 대상으로 쓸 수 없음: [$target]"
        return 1
    fi
    return 0
}


#안전한 삭제 함수 : backups/ 안이 아니면 무조건 거부(지워도 되는 곳만 허용)
