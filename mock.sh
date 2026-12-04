#!/bin/bash
# CKA Killercoda 모의고사 실행기 (회당 15~20문제, 120분)
#   ./mock.sh list                         모의고사와 문제 목록
#   ./mock.sh <E> start [분]               E회 전 문제를 초기화·셋업하고 시계 시작
#   ./mock.sh <E> questions                E회 전 문제 출력
#   ./mock.sh <E> time                     남은 시간
#   ./mock.sh <E> score                    전 문제 채점 후 점수 출력
#   ./mock.sh <E> solutions                전 문제 풀이 출력 (시험이 끝난 뒤에!)
#   ./mock.sh <E> cleanup                  E회가 만든 것을 모두 삭제
#   ./mock.sh <E> <Q>                      Q번 문제만 초기화·셋업한 뒤 출력
#   ./mock.sh <E> <Q> question|validate|solution|cleanup
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$ROOT/lib/common.sh"
usage(){ sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; exit 1; }

if [ "$1" = "list" ] || [ -z "$1" ]; then
  echo "모의고사 문제 목록:"
  sed -n 's/^### \([0-9]회 · Q\)/  \1/p' "$GUIDE_MD"
  [ -z "$1" ] && echo && usage
  exit 0
fi

[[ "$1" =~ ^[0-9]+$ ]] || usage
E=$(printf "%02d" "$((10#$1))"); EX="$ROOT/Mock-Exam-$E"; EN=$((10#$1))
[ -d "$EX" ] || { echo "모의고사 $1회가 없습니다. ./mock.sh list 로 확인하세요."; exit 1; }
CLOCK=/root/.cka-lab/mock$EN-clock

# key <question dir> -> GUIDE.md heading prefix ("1회 · Q3");  title/question in Korean come from GUIDE.md
key(){ echo "${EN}회 · Q$((10#$(basename "$1" | cut -c2-3)))"; }
title(){ ko_q "$(key "$1")" | head -1; }
question(){ show_q "$(key "$1")" "$1/Question.bash"; }

qdir(){ ls -d "$EX"/Q"$(printf "%02d" "$((10#$1))")"-* 2>/dev/null | head -1; }
remaining(){
  [ -f "$CLOCK" ] || { echo "시계가 시작되지 않았습니다 (./mock.sh $EN start)."; return; }
  read -r S M < "$CLOCK"; local left=$(( S + M*60 - $(date +%s) ))
  if [ $left -le 0 ]; then echo "시간 종료 ($(( -left / 60 ))분 초과)."
  else printf "남은 시간: %d:%02d (전체 %d분)\n" $((left/60)) $((left%60)) "$M"; fi
}

if [[ "$2" =~ ^[0-9]+$ ]]; then
  D=$(qdir "$2"); [ -d "$D" ] || { echo "모의고사 $EN회에 $2번 문제가 없습니다."; exit 1; }
  case "${3:-setup}" in
    setup)    no_kind "$D" && exit 1
              echo "==> $(basename "$EX")/$(basename "$D") 셋업 중 ..."
              bash "$D/LabSetUp.bash" || { echo "셋업 중 오류가 났습니다 - 위 출력을 확인하세요."; exit 1; }
              echo; question "$D"
              echo; echo "다 풀었으면:  ./mock.sh $EN $((10#$2)) validate" ;;
    question) question "$D" ;;
    validate) bash "$D/validate.sh" ;;
    solution) cat "$D/SolutionNotes.bash" ;;
    cleanup)  bash "$D/cleanup.sh" && echo "정리 완료." ;;
    *) usage ;;
  esac
  exit
fi

case "${2:-}" in
  start)
    M=${3:-120}; mkdir -p /root/.cka-lab
    echo "==> 모의고사 $EN회 셋업 중 (몇 분 걸립니다) ..."
    for d in "$EX"/Q*; do
      no_kind "$d" | sed 's/^/  - /' | grep . && continue
      if [ -f "$d/ONDEMAND" ]; then echo "  - $(basename "$d"): 이 문제를 풀 차례에 셋업: ./mock.sh $EN $((10#$(basename "$d" | cut -c2-3)))"; continue; fi
      echo "  - $(basename "$d")"
      bash "$d/LabSetUp.bash" > "/root/.cka-lab/mock$EN-$(basename "$d").setup.log" 2>&1 \
        || echo "    셋업 중 오류 - /root/.cka-lab/mock$EN-$(basename "$d").setup.log 확인"
    done
    echo "$(date +%s) $M" > "$CLOCK"
    echo; echo "==> 모의고사 $EN회 시작: $M분. 답 파일은 /root/mock$EN/ 아래에 둡니다."
    echo "    ./mock.sh $EN questions   ./mock.sh $EN <Q> question   ./mock.sh $EN time   ./mock.sh $EN score"
    echo; for d in "$EX"/Q*; do question "$d"; echo; done ;;
  questions) for d in "$EX"/Q*; do question "$d"; echo; done ;;
  time) remaining ;;
  score)
    remaining; echo
    OK=0; N=0
    for d in "$EX"/Q*; do
      no_kind "$d" | sed 's/^/  /' | grep . && continue
      N=$((N+1)); out=$(bash "$d/validate.sh" 2>&1 | sed 's/\x1b\[[0-9;]*m//g')
      res=$(echo "$out" | grep '^결과:' | sed 's/결과: //')
      if echo "$out" | grep -q '^성공 -'; then OK=$((OK+1)); printf "  ${GREEN}[PASS]${NC} %s  (%s)\n" "$(title "$d")" "$res"
      else printf "  ${RED}[FAIL]${NC} %s  (%s)\n" "$(title "$d")" "${res:-채점 안 됨}"; fi
    done
    PCT=$(( OK * 100 / N ))
    NEED=$(( (66 * N + 99) / 100 ))
    echo; echo "점수: $OK/$N ($PCT%) - 합격선 66% ($NEED/$N)."
    [ $PCT -ge 66 ] && echo -e "${GREEN}합격${NC}" || echo -e "${RED}불합격${NC}"
    echo "문제별 상세: ./mock.sh $EN <Q> validate" ;;
  solutions) for d in "$EX"/Q*; do echo "# ===== $(title "$d")"; cat "$d/SolutionNotes.bash"; echo; done ;;
  cleanup)
    for d in $(ls -d "$EX"/Q* | sort -r); do echo "  - $(basename "$d") 정리 중"; bash "$d/cleanup.sh" >/dev/null 2>&1; done
    rm -f "$CLOCK" /root/.cka-lab/mock$EN-*.setup.log; echo "정리 완료." ;;
  *) usage ;;
esac
