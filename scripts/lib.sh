# shellcheck shell=bash
#source로 불러와 쓰는 파일이라 exit와 set -e를 넣지 않는다
#로그함수 : 모든 주요단계를 기록을 터미널뿐 아니라 파일에도 남김
log() {
    local line; line="[$(date "+%Y-%m-%d %H:%M:%S")] [$1] $2"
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
    local end; end=$(date +%s)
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
    local run_at; run_at="$(date "+%Y-%m-%d %H:%M:%S")"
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
safe_delete() {
    local target=$1
    #1. 검사 기준이 사라짐
    if [ -z "$BACKUP_DIR" ]; then
        echo "[ERROR] BACKUP_DIR이 비어 있음: 스크립트 시작 부분에서 BACKUP_DIR을 먼저 정하세요"
        return 1
    fi
    #2. 무엇을 지울지 모름
    if [ -z "$target" ]; then
        echo "[ERROR] 삭제 대상 경로가 비어 있음"
        return 1
    fi
    #3. 글자 검사를 속이고 밖으로 나갈 수 있음
    if [[ $target == *..* ]]; then
        echo "[ERROR] 경로에 ..이 들어 있어 거부: [$target]"
        return 1
    fi
    #4. backups//처럼 폴더 자체를 가리키는 표기 (실험에서 확인)
    if [[ $target == */ ]]; then
        echo "[ERROR] 경로가 /로 끝나 거부: [$target]"
        return 1
    fi
    #5. 허용 구역 밖이거나 backups 자체
    if [[ $target != "$BACKUP_DIR"/?* ]]; then
        echo "[ERROR] BACKUP_DIR 안의 대상이 아니라 거부: [$target]"
        return 1
    fi
    #6. 예상과 다른 상황이므로 멈춤
    if [ ! -e "$target" ]; then
        echo "[ERROR] 삭제 대상이 없음: [$target]"
        return 1
    fi
    #7. 무엇을 지웠는지 모르는 삭제는 하지 않음
    log INFO "삭제: [$target]" || return 1
    rm -r -- "$target"
}
