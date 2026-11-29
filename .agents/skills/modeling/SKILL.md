---
name: modeling
description: ProjectMSThird 건물·시설·소품을 Blender에서 제작하고 GLB·FBX로 납품하거나, Roblox Studio에서 가져와 대상 Place의 ServerStorage에 보관·검증할 때 사용한다.
---

# ProjectMSThird 모델링 및 Studio 임포트

- 제작 전에 기존 배치의 용도·크기·바닥 중심·정면·충돌을 확인한다. 형태와 색으로 주택·상가·창고·시설의 용도를 구분한다. 조립체와 파손 모델은 부품 이름·피벗·경계를 유지한다. 파손 연출의 타이밍과 VFX 제작은 [VFX 제작 스킬](../vfx-production/SKILL.md)을 따른다.
- Blender에서 `.blend` 원본과 GLB 또는 FBX 내보내기 파일을 준비한다. 새 장면으로 다시 불러와 치수·축·피벗·재질·부품 이름을 확인한다. 로컬·Drive 원본 보관과 Git 등록 범위는 [프로젝트 규칙](../../../AGENTS.md)을 따른다.

## Roblox Studio에 가져오기

1. 사용자 지시와 프로젝트 규칙에 따라 대상 Place ID, Edit 모드, Studio 점유와 기존 모델 보관 위치를 확인한다. 새 에셋 등록이 필요하면 지정된 Windows 업로드 경로를 따른다.
2. GLB·FBX 또는 이미 등록된 Roblox 모델을 대상 Place로 가져온다. **임포트 작업 안에서 모델을 `ServerStorage`의 프로젝트 모델 폴더에 넣는다.** 기존 보관 위치를 우선하고, 정해진 위치가 없으면 `ServerStorage.ProjectMSThird_ModelImports` 아래에 작업별 폴더를 사용한다. 임포터가 `Workspace`에 생성하면 가져온 인스턴스를 확인한 뒤 같은 작업에서 그 보관 위치로 옮긴다.
3. 대상 Place의 Edit에서 실제 인스턴스 경로, 이름, 메시 부품 수, 주요 재질·크기·정면을 확인한다. 다른 작업자가 넘겨받아야 하면 그쪽 Studio에서도 같은 경로가 보이는지 확인하거나 인계에 확인 필요로 적는다. Roblox 등록 상태·에셋 ID와 실제 Place의 삽입 결과를 각각 기록한다.
4. 배치 요청이 있으면 보관본을 복제해 게임에 연결하고 기존 타깃 ID·프롬프트·판정을 확인한다. 배치 후에는 Play에서 외형·충돌·상호작용을 검증한다. 임포트가 실패하면 대상 Place와 도구 오류를 기록하고 [프로젝트 규칙](../../../AGENTS.md)에 따라 처리한다.

인계 기록에 GLB·FBX 이름, Roblox 에셋 ID(등록한 경우), 대상 Place ID, `ServerStorage` 경로, Edit·Play 검증 결과를 남긴다.
