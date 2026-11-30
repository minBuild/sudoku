# Firestore 규칙 Playground 케이스 (체크리스트 H6)

대상 규칙: [`firestore.rules`](firestore.rules). Firebase 콘솔 > Firestore > 규칙 > Rules Playground에서 실행하고 결과 칸에 `allow`/`deny`와 실행일을 적습니다.

**상태: 미실행**(2026-10-29, 콘솔 작업 미완료. 브라우저가 연결되지 않음)

## 준비

- 보드 `2026-W44_hard_g1`에 문서 `weekly/2026-W44_hard_g1/entries/uidA`를 콘솔에서 미리 만듭니다: `ms`=120000(int), `nick`="Alpha", `hintUsed`=false, `v`=1(int), `updatedAt`=(timestamp), `expireAt`=(timestamp). 업데이트 케이스(2·3·5)는 이 문서를 기준으로 합니다. 확인이 끝나면 이 문서를 지웁니다(콘솔 삭제는 규칙과 무관).
- "인증"이 `uidA`이면 Playground의 Authenticated를 켜고 Firebase UID에 `uidA`를 넣습니다.
- 기본 데이터(아래 "유효")는 `ms`=100000(int), `nick`="Alpha", `hintUsed`=false, `v`=1(int), `updatedAt`=요청 시각(timestamp), `expireAt`=(timestamp)입니다.
- 규칙은 `updatedAt == request.time`을 요구합니다. Playground에서 서버 시각(serverTimestamp)을 지정할 수 없어 allow 케이스(1~3)가 `deny`로 나오면, 결과 칸에 그 사실을 적고 실기기 확인(체크리스트 H9)으로 대신합니다. 규칙을 고쳐서 통과시키지 않습니다.

## 케이스

| # | 케이스 | 경로 | 인증 | 데이터 | 기대 | 결과 | 실행일 |
|---|---|---|---|---|---|---|---|
| 1 | 본인 기록 생성 | `create` `weekly/2026-W44_hard_g2/entries/uidA` (새 보드, 문서 없음) | uidA | 유효 | allow | 미실행 | |
| 2 | 더 빠른 기록으로 갱신 | `update` `weekly/2026-W44_hard_g1/entries/uidA` | uidA | 유효, `ms`=100000 (기존 120000보다 작음) | allow | 미실행 | |
| 3 | 닉네임만 변경 | `update` `weekly/2026-W44_hard_g1/entries/uidA` | uidA | 기존과 같고 `nick`="Beta", `updatedAt`만 바뀜 (`ms`=120000 유지) | allow | 미실행 | |
| 4 | 다른 사람 uid에 쓰기 | `create` `weekly/2026-W44_hard_g2/entries/uidB` | uidA | 유효 | deny | 미실행 | |
| 5 | 더 느린 기록으로 갱신 | `update` `weekly/2026-W44_hard_g1/entries/uidA` | uidA | 유효, `ms`=150000 (기존보다 큼), `nick` 그대로 | deny | 미실행 | |
| 6 | 허용되지 않은 필드 추가 | `create` `weekly/2026-W44_hard_g2/entries/uidA` | uidA | 유효 + `score`=1 | deny | 미실행 | |
| 7 | 힌트 사용 기록 | `create` `weekly/2026-W44_hard_g2/entries/uidA` | uidA | 유효, `hintUsed`=true | deny | 미실행 | |
| 8 | 시간 범위 밖 | `create` `weekly/2026-W44_hard_g2/entries/uidA` | uidA | 유효, `ms`=5000 (< 10000) | deny | 미실행 | |
| 9 | 비로그인 쓰기 | `create` `weekly/2026-W44_hard_g2/entries/uidA` | 없음 | 유효 | deny | 미실행 | |
| 10 | 삭제 | `delete` `weekly/2026-W44_hard_g1/entries/uidA` | uidA | - | deny | 미실행 | |

- allow 3개(1~3), deny 7개(4~10).
- 8번은 `ms`=86400001(> 24시간)로도 한 번 더 확인하면 좋습니다(선택).
- 결과가 기대와 다르면 규칙을 게시하지 말고 원인을 README §Firebase에 기록합니다.

## 도시 도전 케이스 (2026-11-30 추가, 같은 날 주간 초기화로 변경)

준비: 인증 `uidA`. `<이번 주>`는 주 번호 `floor((지금 ms + 259200000) / 604800000)`이고 2026-11-30(월)~12-06 주는 `2970`, `<지난주>`는 1을 뺀 값입니다. 시작 기록 `cityStarts/uidA/a/<이번 주>_seoul-kr_g1_hard_0` 을 콘솔에서 만듭니다(`at`=지금 timestamp, `exp`=timestamp). 1등 문서는 도시마다 하나인 `cityChamps/seoul-kr_g1`, 필드 `hard`이고 기본 1등 값은 `{ms: 180000(int), nick: "Alpha", uid: "uidA", att: 0(int), at: 요청 시각, wk: "<이번 주>"}` 입니다. `at == request.time` 때문에 allow 케이스가 Playground에서 `deny` 로 나오면 그 사실을 적고 실기기 확인(체크리스트 H15)으로 대신합니다.

- **2026-11-30 Playground 확인**: C1 경로로 `weekOf(request.time)` 값을 펼쳐 보니 처음 게시본은 `"2970.0"`(`math.floor`가 실수)이라 `int()`로 고쳐 다시 게시했고, 고친 뒤 `"2970"`이 나오며 평가가 주 비교를 지나 `keys()`까지 진행함을 확인했습니다(전체 결과는 `at == request.time` 때문에 deny).

| # | 케이스 | 경로 | 인증 | 데이터 | 기대 | 결과 | 실행일 |
|---|---|---|---|---|---|---|---|
| C1 | 시작 기록 만들기 | `create` `cityStarts/uidA/a/<이번 주>_seoul-kr_g1_hard_1` | uidA | `{at: 요청 시각, exp: timestamp}` | allow | 주 비교 통과 확인(전체는 `at` 때문에 deny) | 2026-11-30 |
| C2 | 다른 사람 시작 기록 | `create` `cityStarts/uidB/a/<이번 주>_seoul-kr_g1_hard_1` | uidA | 같음 | deny | 미실행 | |
| C3 | 지난주 시작 기록 | `create` `cityStarts/uidA/a/<지난주>_seoul-kr_g1_hard_1` | uidA | 같음 | deny | 미실행 | |
| C4 | 시작 기록 읽기·수정·삭제 | `get`/`update`/`delete` `cityStarts/uidA/a/...hard_0` | uidA | - | deny | 미실행 | |
| C5 | 1등 처음 만들기 (시작 3분 뒤) | `create` `cityChamps/seoul-kr_g1` | uidA | `{hard: 기본값}` | allow | 미실행 | |
| C6 | 하한보다 빠른 기록 | `create` 같은 경로 | uidA | `hard.ms`=59999 (< 60000) | deny | 미실행 | |
| C7 | 시작 기록 없는 시도 번호 | `create` 같은 경로 | uidA | `hard.att`=7 | deny | 미실행 | |
| C8 | 시작부터 잰 시간보다 30초 넘게 짧은 기록 (시작 10분 뒤 ms=120000) | `create` 같은 경로 | uidA | `hard.ms`=120000 | deny | 미실행 | |
| C9 | 이번 주 1등을 더 느린 기록으로 덮어쓰기 | `update` (기존 hard.ms=180000, hard.wk=`<이번 주>`) | uidA | `hard.ms`=200000 | deny | 미실행 | |
| C10 | 남의 1등 닉네임 바꾸기 | `update` (기존 hard.uid=uidB) | uidA | `hard.nick`="X" 만 바뀜 | deny | 미실행 | |
| C11 | 두 난이도를 한 번에 바꾸기 | `update` | uidA | `easy`·`hard` 동시 | deny | 미실행 | |
| C12 | 1등 삭제 | `delete` `cityChamps/seoul-kr_g1` | uidA | - | deny | 미실행 | |
| C13 | 지난주 1등을 더 느린 기록으로 바꾸기 (매주 초기화) | `update` (기존 hard.ms=61000, hard.wk=`<지난주>`, hard.uid=uidB) | uidA | `hard` = 기본값(ms 180000, wk `<이번 주>`) | allow | 미실행 | |
| C14 | 지난주 표시로 기록 쓰기 | `create` `cityChamps/seoul-kr_g1` | uidA | 기본값에서 `hard.wk`=`<지난주>` | deny | 미실행 | |

- allow 3개(C1·C5·C13), deny 11개.
