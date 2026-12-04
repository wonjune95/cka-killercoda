#!/bin/bash
# CKA Killercoda 연습 랩 실행기
#   ./lab.sh list                 전체 문제 목록
#   ./lab.sh <N>                  랩 N을 초기화하고 셋업한 뒤 문제 출력
#   ./lab.sh <N> question         문제 다시 보기
#   ./lab.sh <N> validate         답 채점
#   ./lab.sh <N> solution         풀이 보기
#   ./lab.sh <N> cleanup          랩(과 내 답)이 만든 것을 모두 삭제
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$ROOT/lib/common.sh"

usage(){ sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; exit 1; }

if [ "$1" = "list" ] || [ -z "$1" ]; then
  echo "문제 목록:"
  sed -n 's/^### 랩 /  /p' "$GUIDE_MD"
  [ -z "$1" ] && echo && usage
  exit 0
fi

[[ "$1" =~ ^[0-9]+$ ]] || usage
N=$(printf "%02d" "$((10#$1))"); NN=$((10#$1))
DIR=$(ls -d "$ROOT"/Question-"$N"-* 2>/dev/null | head -1)
[ -d "$DIR" ] || { echo "$1번 랩이 없습니다. ./lab.sh list 로 확인하세요."; exit 1; }
ACTION="${2:-setup}"

case "$ACTION" in
  setup)
    no_kind "$DIR" && exit 1
    echo "==> $(basename "$DIR") 셋업 중 ..."
    bash "$DIR/LabSetUp.bash" || { echo "셋업 중 오류가 났습니다 - 위 출력을 확인하세요."; exit 1; }
    echo; echo "==> 문제"; show_q "랩 $NN" "$DIR/Question.bash"
    echo; echo "다 풀었으면:  ./lab.sh $NN validate      막히면:  ./lab.sh $NN solution" ;;
  question) show_q "랩 $NN" "$DIR/Question.bash" ;;
  validate) bash "$DIR/validate.sh" ;;
  solution) cat "$DIR/SolutionNotes.bash" ;;
  cleanup)  bash "$DIR/cleanup.sh" && echo "정리 완료." ;;
  *) usage ;;
esac
