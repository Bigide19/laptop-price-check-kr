<div align="center">

<img src="docs/images/icon.svg" alt="노트북과 원화 가격표 아이콘" width="96" />

<h1>laptop-price-check-kr</h1>

<p><b>한국 중고 시장 전용: 이 노트북, 이 가격에 사도 될까요?</b></p>

<p>
  <img src="https://img.shields.io/badge/Claude_Code-skill-D97757?style=flat" alt="Claude Code skill" />
  <img src="https://img.shields.io/badge/Codex-skill-10A37F?style=flat" alt="Codex skill" />
  <img src="https://img.shields.io/badge/market-Korea-0047A0?style=flat" alt="Korean market" />
  <img src="https://img.shields.io/badge/license-MIT-blue?style=flat" alt="MIT License" />
</p>

<p><sub>A Claude Code / Codex skill that checks fair used laptop prices in the Korean market.</sub></p>

</div>

회사에서 쓰던 노트북을 넘겨받을 때나 중고로 사고팔 때, 제시받은 가격이 적당한지 판단하기는 생각보다 어렵습니다. 검색하면 나오는 평균가에는 다른 용량이나 다른 칩 모델이 섞여 있고 누군가 "업체에서는 더 싸던데"라고 하면 그 가격이 정말 같은 모델인지 확인하기도 번거롭습니다.

이 스킬은 Claude Code나 Codex가 그 조사를 대신하게 합니다. 먼저 노트북의 정확한 사양과 배터리 상태를 기기에서 직접 읽습니다. 그다음 중고나라, 당근, MacSa, 업체 매물에서 같은 스펙끼리만 비교해 적정가 범위를 냅니다.

## 설치

**Claude Code**: 대화창에 아래 한 줄을 입력합니다.

```text
/plugin install laptop-price-check-kr --marketplace Bigide19/laptop-price-check-kr
```

**Codex, Gemini CLI, Cursor 등**: 터미널에서 [skills CLI](https://github.com/vercel-labs/skills)로 설치합니다.

```bash
npx skills add Bigide19/laptop-price-check-kr -g
```

설치한 뒤에는 에이전트 세션을 다시 시작해야 새 스킬이 보입니다. Claude Code에서는 `/laptop-price-check-kr`만 입력해도 실행됩니다.

<details>
<summary>직접 설치하기 (clone과 symlink)</summary>

```bash
git clone https://github.com/Bigide19/laptop-price-check-kr ~/Projects/laptop-price-check-kr

# Claude Code
ln -s ~/Projects/laptop-price-check-kr/skills/laptop-price-check-kr ~/.claude/skills/laptop-price-check-kr
# Codex
ln -s ~/Projects/laptop-price-check-kr/skills/laptop-price-check-kr ~/.codex/skills/laptop-price-check-kr
```

</details>

> [!NOTE]
> Codex는 기본 샌드박스에서 네트워크를 막습니다. 이때는 매물 페이지를 직접 읽지 못하고 웹 검색 결과만 사용하므로 정확도가 떨어집니다. 매물까지 읽게 하려면 네트워크를 허용해서 실행하세요.
>
> ```bash
> codex --sandbox workspace-write -c sandbox_workspace_write.network_access=true
> ```

### 필요한 도구

| 도구 | 쓰임 | 필요 여부 |
|---|---|---|
| Claude Code 또는 Codex | 스킬을 실행합니다 | 둘 중 하나 |
| 웹 검색, `curl` | 매물과 시세표를 읽습니다 | 필수 |
| macOS 또는 Windows | "이 노트북"의 사양과 상태를 읽을 때만 필요합니다 | 선택 |

## 사용법

Claude Code에서는 `/laptop-price-check-kr`, Codex에서는 `$laptop-price-check-kr`로 실행합니다. 평소처럼 말해도 스킬이 호출됩니다.

```text
이 노트북 중고 시세 조사해줘. 회사에서 OOO만원에 사라는데 적당한지 봐줘
맥북프로 14 M3 Pro 18GB 512GB 중고로 팔려는데 얼마 받으면 될까
LG 그램 16Z90SP 중고 시세 알려줘. 같은 스펙 싼 매물 있으면 링크도
```

다른 사람이 다른 가격을 근거로 들면, 그 메시지나 스크린샷을 함께 주세요. 그 가격이 어느 모델의 시세인지 확인해 줍니다.

## 무엇을 하나요

```mermaid
flowchart LR
  A[사양 고정] --> B[기준가 확인]
  B --> C[같은 스펙 매물 수집]
  C --> D[시세표, 업체가 교차 확인]
  D --> E[상태 반영]
  E --> F[제시가 판정]
  F -.반론이 있으면.-> G[인접 모델 가격 비교]
```

- 사양을 먼저 고정합니다. Mac은 칩, 메모리, SSD, 화면 크기를 파트 넘버로 확인하고 Windows는 마케팅 이름 대신 모델 코드로 확인합니다.
- 이 기기에서 실행하면 배터리 실측 용량, 사이클, SSD 상태, MDM 등록 여부를 읽기 전용으로 확인합니다. 시리얼 번호는 출력하지 않습니다.
- 사이트 평균가 대신 매물을 하나씩 봅니다. 스펙이 다른 매물, 삽니다 글, 미개봉 제품, 사기 경고 글은 빼고 몇 건을 뺐는지도 알려 줍니다.
- 모든 가격에 근거를 붙입니다. 호가인지, 거래가인지, 업체 판매가인지, 시세표 값인지 구분합니다.
- 상태 차이는 정해진 금액이 아니라 기준으로 반영합니다. 배터리, 정품 충전기, 박스, 찍힘, 남은 보증 기간이 그 기준입니다.
- 회사 노트북이라면 넘겨받기 전에 풀어야 할 잠금도 확인합니다. MDM, DEP나 Autopilot, 나의 찾기, Windows 볼륨 라이선스가 여기에 해당합니다.

## 결과 예시

결과는 터미널에서 읽기 좋게 표로 나옵니다. 아래 숫자는 자리표시자이고 실제 결과에는 조사한 매물의 가격과 링크가 들어갑니다.

> **판정**: 제시가 OOO만원은 적정가 범위보다 OO만원(OO%) 낮습니다. (범위 안이나 높은 경우에도 같은 형식으로 판정합니다)

| 항목 | 값 |
|---|---|
| 모델 | MacBook Pro 16" (칩, 메모리, SSD) |
| 제시가 | OOO만원 |
| 적정가 범위 | OOO만~OOO만원 (호가 기준 추정) |
| 같은 스펙 최저 정상 매물 | 제시가보다 싼 매물 없음 |

| 가격 (근거) | 판매자 | 배터리 | 구성, 보증 | 외관, 등록 | 링크 |
|---|---|---|---|---|---|
| OOO만원 (호가) | 개인 | OO% | 충전기, 박스 없음 | 생활기스, O일 전 | 중고나라 |
| OOO만원 (거래완료) | 개인 | OO% | 충전기, 박스 | 깨끗함, O주 전 | 당근 |
| OOO만원 (업체가) | 업체 | OO% | B급 | 찍힘, O주 전 | 중고나라 |

<details>
<summary>전체 양식 보기</summary>

결과는 아래 순서의 표로 구성됩니다.

| 표 | 내용 |
|---|---|
| 요약 | 모델, 제시가, 적정가 범위, 판정, 같은 스펙 최저 매물 |
| 이 노트북 | 배터리, SSD, 관리 상태와 잠금, 구성품, 외관과 보증, 그리고 각 항목이 가격에 주는 영향 |
| 같은 스펙 매물 | 가격과 근거, 판매자, 배터리, 구성품, 외관, 링크, 그리고 제외한 매물 수 |
| 교차 확인 | 시세표, 업체 판매가, 출시가와 후속 모델 |
| 적정가 산정 | 범위를 정한 요인과 방향 |
| 확인 목록 | 사는 쪽이나 파는 쪽이 거래 전에 할 일 |

파는 쪽이고 제시가가 없으면 추천 등록가와 안 팔릴 때 내릴 선을 알려 줍니다. 다른 사람이 근거로 든 가격이 있으면 반론 검증 표가 추가됩니다.

</details>

## Claude Code가 없다면

웹 검색이 되는 ChatGPT나 Claude 웹 채팅에 아래 프롬프트를 붙여 넣으세요. 기기 상태를 직접 읽지는 못하니, 배터리 상태와 외관은 직접 적어 주세요.

```text
한국 중고 시장 기준으로 아래 노트북의 적정 중고가를 조사해 줘.

- 모델: [정확한 모델명, 칩/CPU, 메모리, SSD, 화면 크기, 연식]
- 상태: [배터리 성능 %, 사이클, 외관, 박스와 충전기 유무, 남은 보증]
- 제시받은 가격: [금액] / 나는 [사는 쪽, 파는 쪽]

조사 규칙
1. 사이트 평균가는 쓰지 말고, 중고나라와 당근 매물을 하나씩 봐.
   스펙이 다른 매물, 삽니다 글, 미개봉, 사기 경고 글은 빼고 몇 건을 뺐는지 알려 줘.
2. 같은 스펙 매물을 4건 이상 찾고, 가격, 상태, 판매자 유형, 링크를 표로 정리해 줘.
3. Mac이면 MacSa(macsa.kr/price) 시세표를, 업체 B급과 A급 판매가는 상한선으로 함께 봐.
4. 모든 가격에 호가, 거래가, 업체가, 시세표 중 무엇인지 표시해 줘.
   당근 거래완료 글의 가격은 마지막 호가로 표시하고, 거래가를 못 찾았으면 호가 기준이라고 밝혀 줘.
5. 배터리, 충전기, 박스, 찍힘, 보증을 반영해 적정가 범위를 내고, 제시가가 범위의 어디에 있는지 판정해 줘.
6. 같은 스펙에서 제시가보다 싼 정상 매물이 있으면 링크를 줘.
7. 다른 가격을 근거로 든 사람이 있으면, 그 가격이 같은 스펙인지 아니면 메모리가 적거나 이전 세대인 모델의 시세인지 확인해 줘.
```

<details>
<summary>이 노트북에서 읽는 항목</summary>

| 항목 | macOS (`mac_spec.sh`) | Windows (`win_spec.ps1`) |
|---|---|---|
| 모델 | 모델명, 식별자, 파트 넘버 | 제조사, 모델, 제품 버전, SKU |
| 성능 | 칩, CPU와 GPU 코어 수, 메모리 | CPU, 메모리 모듈, GPU |
| 화면 | 내장 디스플레이 해상도 | 패널 크기(추정), 현재 해상도와 주사율 |
| 저장장치 | 용량, SSD 모델, S.M.A.R.T. 상태 | 디스크별 용량, 상태, 마모율(관리자 권한 필요) |
| 배터리 | 사이클, 실측 용량과 설계 용량 비율 | 설계 용량 대비 완충 용량, 사이클 |
| 관리 상태 | MDM, DEP 등록, 활성화 잠금, FileVault | Entra ID와 도메인 가입, MDM, Autopilot, 라이선스 채널, BitLocker |

두 스크립트 모두 읽기만 하고 시리얼 번호, UUID, 회사를 알 수 있는 MDM 서버 주소나 테넌트 이름은 출력하지 않습니다. 스크립트 위치는 `skills/laptop-price-check-kr/scripts/`입니다. 스킬 없이 레포 루트에서 직접 실행할 수도 있습니다.

```bash
# macOS
bash skills/laptop-price-check-kr/scripts/mac_spec.sh
```

```powershell
# Windows (관리자 권한 없이 실행됩니다. 일부 항목은 관리자 권한이 있어야 보입니다)
powershell -ExecutionPolicy Bypass -File skills\laptop-price-check-kr\scripts\win_spec.ps1
```

</details>

## 한계

> [!NOTE]
> 한국 중고 시장(중고나라, 당근, MacSa, 국내 업체)만 봅니다. eBay 같은 해외 시세는 사용자가 따로 요청할 때만 참고합니다.

- 국내 중고 거래는 실제 거래가를 구하기 어렵습니다. 가장 가까운 근거는 당근 거래완료 글에 남은 마지막 가격이고 나머지는 호가를 기준으로 추정합니다. 결과에는 어떤 가격을 근거로 삼았는지 밝힙니다.
- 사이트 구조가 바뀌면 일부 출처를 읽지 못할 수 있습니다. 이때는 웹 검색으로 대신하고 어느 출처를 못 읽었는지 알려 줍니다.
- Windows 스크립트(`win_spec.ps1`)는 아직 실제 Windows 기기에서 실행해 보지 못했습니다. 문제가 생기면 이슈로 알려 주세요.

> [!WARNING]
> 결과는 시장 시세를 추정한 값이지 감정가가 아닙니다. 회계 처리나 법적 근거로 사용하지 마세요. 스킬은 로그인, 판매자 연락, 구매를 하지 않습니다.

## 기여하기

이슈와 PR 모두 환영합니다. 특히 아래 내용이 도움이 됩니다.

- Windows 기기에서 `win_spec.ps1`을 실행한 결과(시리얼 번호는 출력하지 않습니다)
- 새로 쓸 만한 국내 시세 출처, 또는 바뀐 사이트 구조

fork한 뒤 브랜치를 만들어 PR을 올려 주세요.

## 라이선스

[MIT](LICENSE)
