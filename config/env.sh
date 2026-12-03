# shellcheck shell=bash
#psql이 옵션 대신 읽는 환경 변수
#비밀번호는 pgpass.conf가 담당
#PGHOST는 pgpass.conf와 맞춰 localhost
export PGHOST=localhost
export PGPORT=5432
export PGUSER=postgres
export PGDATABASE=portfolio_db
export PROJECT_DIR="C:/Users/SAMSUNG/Desktop/project/project_2"

#보호대상 변수, 어떤 스크립트도 이 값을 바꾸지 않으며, PGDATABASE와 뜻이 다르다.
export PROTECTED_DB=portfolio_db

export BACKUP_DIR="$PROJECT_DIR/backups"
export LOG_DIR="$PROJECT_DIR/logs"
export METRICS_FILE="$LOG_DIR/metrics.csv"
export REPORT_DIR="$PROJECT_DIR/reports"
export SQL_DIR="$PROJECT_DIR/sql"

#인코딩 UTF-8로 고정, 한글데이터 깨지지 않게 하기위함
export PGCLIENTENCODING=UTF8

#Git Bash의 경로자동변환을 끔
#psql·pg_dump는 리눅스식 경로를 이해하지 못하므로, 변환을 끈 상태에서는 경로를 C:/Users/... 형식으로 넘긴다
export MSYS_NO_PATHCONV=1

#이 터미널과 모든 스크립트에서 메시지를 영어로 통일
#Git Bash와 Windows 프로그램 사이에서 한글 메시지가 깨짐, 결과 파일에 인코딩이 섞임
#PGOPTIONS로 서버의 lc_messages를 바꾸는 것은 슈퍼유저 권한만 가능, 백업 전용 최소 권한 계정 변경시 오류발생가능성
export LC_MESSAGES=C
export PGOPTIONS="-c lc_messages=C"
