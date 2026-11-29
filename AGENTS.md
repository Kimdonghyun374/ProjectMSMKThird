# ProjectMSThird 작업 규칙

한국어로 소통한다. 작업 시작 시 컴퓨터 이름, 저장소 경로, Git 상태와 TODO.md, HISTORY.md를 확인한다. 원격이 연결되면 fetch 후 필요할 때 pull --ff-only 한다. 다른 작업자의 변경을 보존한다. 공용 작업은 TODO에 선점하고 작업 단위별 기록과 커밋을 남긴다. 연결된 프로젝트 전용 원격으로 동기화한다.

## 작업 환경

Windows 작업 경로는 C:\ProjectMSThird이다. Mac은 Studio 작업 기본 담당이며 새 프로젝트의 Mac 경로와 대상 Place ID는 아직 지정되지 않았다. Windows는 사용자가 직접 지정한 작업을 수행한다. Astra 사용은 작업별 사전 승인과 Medium 추론 수준이 필요하다.

## Studio

사용자 지시가 있는 작업만 한 에이전트가 수행한다. MCP에서 대상 Place ID와 Edit 모드를 대조한다. 연결 실패 시 대체 조작은 사용자와 협의한다. TODO 점유, 최근 백업과 작업 기록, 다른 세션의 Play 여부를 먼저 확인한다. Studio 사용 중 표시는 공용 TODO에 기록하고 동기화한다. 수정 전 ServerStorage.ProjectMSThirdBackups에 백업한다. UpdateSourceAsync와 Source를 함께 적용하고 편집기와 저장된 소스가 같은지 확인한다. Play 후 Edit 복귀와 임시 러너 제거를 확인한다. Save/Publish는 사용자 지시가 필요하다.

## 제작과 기록

정식 시각 에셋은 art-reference 절차로 시안을 확인한다. 임시 모델은 형태와 색으로 용도를 구분한다. UI는 Edit 미리보기를 함께 유지한다. 세부 절차는 .agents/skills에 있다. 코드는 한 줄에 한 동작을 쓰고 역할이 드러나는 이름과 필요한 한국어 주석을 사용한다. 작업 후 HISTORY.md에 KST 날짜·실행 컴퓨터·변경·검증·남은 일을 기록한다.

Git에는 스크립트와 문서를 등록한다. 바이너리 원본은 로컬과 프로젝트 전용 Drive 위치에 보관한다. 이미지 업로드는 사용자 주 PC에서 진행한다. 사운드는 ElevenLabs에서 제작하고 사용자가 직접 듣고 승인한 완성본을 업로드한다. 자격 증명과 실제 플레이어 정보는 커밋하지 않는다.
