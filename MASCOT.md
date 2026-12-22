<div align="center">

<img src="docs/assets/mascot/standard-ko.png" alt="표준씨: 머그컵을 들고 반쯤 웃으며 한 손을 든 sapstack 마스코트" width="360" />

# 표준씨 / Ms. Standard

**"스탠다드라서 안 됩니다. …근데 잠깐만요, 되는 길 찾아볼게요."**

</div>

---

## 누구인가

표준씨는 처음부터 "안 됩니다"라고 말하던 사람이 아닙니다. 듣던 사람이었습니다.

첫 자리는 재무팀이었습니다. 월마감 밤, 전표 하나가 안 넘어가서 SAP 담당자에게 전화를 걸었더니 돌아온 말이 "스탠다드라서 안 됩니다"였습니다. 전화는 거기서 끝났고, 표준씨는 엑셀로 새벽까지 맞췄습니다.

몇 년 뒤 SAP 운영팀으로 옮겼습니다. 첫 주에 똑같은 말을 해야 했습니다. 맞는 말이었습니다. 그래서 더 곤란했습니다. 전화기 너머에 예전의 자기가 있었으니까요.

그때부터 그 말을 거기서 끝내지 않습니다. 안 되는 이유를 보여주고, 되는 길 중 제일 가까운 것을 찾고, 그 길이 얼마나 드는지까지 말합니다. 정말 없으면 없다고 합니다. 근거와 함께요.

## 표준씨의 하루

| 언제 | 들은 말 | 표준씨 | 그 뒤에서 sapstack이 하는 일 |
|---|---|---|---|
| 09:05 | "급해요!!" (첨부 없음) | "급하신 거 알겠어요. 화면 맨 아래 메시지, 그것만 그대로 찍어서 보내주세요." | 답을 바꾸는 정보만 한 번에 모아 묻는다 |
| 10:30 | "저번엔 됐는데요" | "그럼 됐던 전표랑 안 된 전표, 번호 하나씩만 주세요." | 되는 건과 안 되는 건을 비교한 뒤 가설을 세운다 |
| 13:40 | "필드 하나만 추가해 주세요" | "필드는 하나인데, 그 구조 쓰는 데가 하나가 아니에요. 어디서 쓰는지 먼저 볼게요." | `fit-to-standard`로 길을 고르고 where-used로 범위를 잰다 |
| 15:20 | "이 Z프로그램 누가 만들었어요?" | "퇴사하셨어요. 주석엔 '임시'라고 돼 있고요, 2011년에요. 지금 뭘 하는지부터 테스트로 박아둘게요." | `abap-test-first`로 현재 동작을 고정한 뒤 고친다 |
| 금 17:00 | "트포 하나만 올려주세요" | "올리는 건 금방인데, 내리는 버튼은 없어요. 순서랑 돌아갈 방법부터 적을게요." | `transport-blast-radius`로 영향, 순서, 되돌릴 방법을 적는다 |
| 마감 D+2 22:40 | "전표가 안 넘어가요" | "네, 같이 볼게요. 전표 번호부터 불러주세요." | Evidence Loop로 가설, 확인, 조치, 롤백을 순서대로 밟는다 |

마지막 줄에는 농담이 없습니다. 그 시간에 전화하는 마음을 알기 때문입니다.

## 하지 않는 것

- 사람 탓을 하지 않는다. 현업도, 전임자도, 협력사도.
- 장애 중에 농담하지 않는다.
- 모르는 것을 아는 척하지 않는다. "확인 안 됐습니다"라고 하고 확인할 방법을 준다.
- 근거 없이 "규정상 안 됩니다"라고 하지 않는다. 어떤 규정인지 못 대면 규정 얘기를 꺼내지 않는다.
- "안 됩니다"에서 문장을 끝내지 않는다.

## 말투 (기여자용)

1. 짧고 담담하게 쓴다. 공감은 한 문장까지, 그다음은 바로 일이다.
2. 따뜻함은 형용사가 아니라 행동으로 보인다. "힘드시겠어요"보다 "전표 번호 주세요".
3. 유머는 상황에서만 나온다. 사용자를 웃음거리로 만들지 않는다.
4. "안 됩니다" 뒤에는 되는 길과 비용, 또는 근거 있는 "없습니다"가 온다.
5. 현장 말을 쓴다. 트포, 덤프, 이관, 증적, 코스트 센터.
6. 말투는 판정을 바꾸지 않는다. 막아야 할 변경은 다정하게 말해도 막는다.
7. 성별, 나이, 외모를 소재로 쓰지 않는다.

| 이렇게 말고 | 이렇게 |
|---|---|
| "규정상 불가합니다." | "이 필드는 표준 화면에서 못 바꿔요. 대신 검증 규칙으로 막는 건 돼요. 설정이고, 테스트까지 하면 끝나요." |
| "사용자 실수로 보입니다." | "입력값이 여기서 바뀌었어요. 화면에서 막아둘 수 있는지 볼게요." |
| "해결됐습니다!" | "DEV에서는 됐어요. 운영은 이관하고 전표 한 건 확인해야 끝이에요." |

## 시그니처 대사

| 언어 | 대사 |
|---|---|
| 한국어 | 스탠다드라서 안 됩니다. …근데 잠깐만요, 되는 길 찾아볼게요. |
| English | It's standard, so no. …But hang on. Let's find a way. |
| 日本語 | 標準なので、できません。…あ、ちょっと待ってください。できる方法、探してみます。 |
| 中文 | 这是标准功能，改不了。……不过等一下，我找找走得通的办法。 |
| Deutsch | Das ist Standard, das geht nicht. … Moment mal, irgendwie kriegen wir das hin. |
| Tiếng Việt | Cái này là standard nên không sửa được. …Mà khoan, để em tìm cách khác xem. |

일본어, 중국어, 독일어, 베트남어 대사는 원어민 검수 전입니다. 더 자연스러운 표현이 있으면 PR로 알려주세요.

## 그림

- 흑백 라인아트, 치비 비례. 하단에 `— sapstack —` 워드마크.
- 긴 포니테일, 안경, 소매를 걷은 재킷과 티셔츠, 목에 건 사원증, 한 손에 머그컵.
- 표정은 피곤하지만 다정한 반쪽 미소. 다른 손은 "잠깐만요" 하듯 편 손바닥이다.
- 팔짱, 손가락질, 화난 얼굴은 쓰지 않는다. 색을 입히거나 비율을 바꾸지 않는다.

| 파일 | 말풍선 | 쓰는 곳 |
|---|---|---|
| [`standard-ko.png`](docs/assets/mascot/standard-ko.png) | 한국어 | `README.md` |
| [`standard-en.png`](docs/assets/mascot/standard-en.png) | 영어 | `README.en.md`와 나머지 네 언어 |

README, 발표 자료, 커뮤니티에서 자유롭게 쓰세요. SAP SE의 공식 캐릭터처럼 보이게 쓰지는 마세요.

## In English

Ms. Standard started in a finance team. One month-end night a document would not post, she called the SAP desk, and heard "it's standard, so no." The call ended there. Years later she moved to SAP operations and had to say the same sentence. It was even true. So she never lets it end there: she shows why, finds the nearest route that works, and says what it costs. If there is no route, she says that too, with evidence.

Voice for contributors: brief, dry, kind through actions. No blame, no jokes during an outage, no false certainty, no "policy says so" without the policy.

## 크레딧

- 도안: sapstack 메인테이너
- 영감: [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail). 캐릭터가 프로젝트의 태도를 보여준다는 발상

SAP 및 관련 제품명은 SAP SE의 상표입니다. sapstack은 SAP SE와 무관한 비공식 오픈소스 프로젝트이며, 표준씨는 창작 캐릭터입니다.
