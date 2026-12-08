# WMS 실습

[GitHub 저장소](https://github.com/sk-devax-training/sk-cursor3-wms)

## 실습 소개

Cursor(Grok Build 앱, 3.24.18 이상)를 활용해 창고관리 시스템(WMS)을 구현하는 실습입니다. Java 소스와 프론트엔드 구현, DDL·시드·초기화 SQL은 실습 과정에서 작성합니다.

- 백엔드: Java 21, Spring Boot 3.5.4, MyBatis, Gradle Wrapper
- 패키지·Gradle group: `com.execnt.wms`
- 프론트엔드: Vue 3 CDN
- DB: PostgreSQL 17, 학생별 개인 DB·계정 (예: `student01` → `wms01`), 업무 스키마 `wms`
- 기능 출발점: 입고·출고·대시보드·상태 전이(F1~F4)

## 시작하기

1. 교육 안내 페이지의 환경설정 가이드(프로그램 목록·다운로드, Cursor 설치·첫 실행)를 따라 준비한 뒤 이 저장소 루트를 Cursor에서 엽니다. ZIP으로 받았으면 압축을 푼 폴더를 엽니다.
2. [실습 시작 안내](docs/00.guide/START-HERE.md)에서 시작 상태를 확인합니다.
3. [실습 수행 순서와 환경 준비](docs/00.guide/PRACTICE-ORDER.md)를 따라 분석 → DB 모델링 → Java·Gradle·DB 접속·MCP·Live Server 준비를 진행합니다.
4. [08번 순차 개발](docs/00.guide/08-sequential-dev.md)의 `@db-architect`로 모델 적용·검증을 마친 뒤 UI·백엔드·프론트엔드 개발을 이어 갑니다.

실제 DB 접속 정보는 환경변수로 전달합니다. `.env.example`은 변수 목록일 뿐 Spring Boot가 자동으로 읽는 파일이 아닙니다. `backend/src/main/resources/application.yml.example`을 같은 폴더의 `application.yml`로 복사하여 사용합니다.

DB 주소·학생 계정 입력·DBeaver 설정은 [DB 접속 안내](docs/00.guide/DB-CONNECT.md)를 참고하세요. **허용된 네트워크에서 TLS(암호화)로 접속하며 배포본의 CA 인증서로 서버를 검증합니다.**

Cursor에서 PostgreSQL MCP를 쓰려면 [MCP 설정 매뉴얼](docs/00.guide/11-mcp.md)을 따르세요. `.cursor/mcp.json`은 Git에 올리지 않습니다.

백엔드는 [Gradle 빌드·실행 매뉴얼](docs/00.guide/13-gradle.md)대로 JDK·`SPRING_DATASOURCE_*`·`bootRun`을 맞춥니다.

프론트 화면은 [Live Server 설치·실행 매뉴얼](docs/00.guide/12-live-server.md)대로 `frontend/index.html`을 띄우고, 백엔드(`8080`)와 `frontend/js/api.js`의 `API_BASE`를 맞춥니다.

## 폴더 구성

- `.cursor/`: Rules 7종, Commands 6종, Skills 2종, Agents 8종과 Hooks 예시
- `backend/`: Gradle 기반, 실행 설정 예시. 애플리케이션 소스 미작성
- `frontend/`: Vue 3 CDN SPA 작성 위치. 시작 시 비어 있으며 실습에서 `index.html`, `views/`, `components/`를 만든다
- `database/`: DDL·시드·DB 검증 도구
- `docs/`: 기본 PRD, 개발 표준, 실습 가이드
- `scripts/`: Bash 기반 기동·종료·API 검증 도구. 구현 완료 후 사용

Hooks는 `.cursor/hooks.json.example`로만 제공합니다. Bash·Python 등 실행 환경 확인 후 필요하면 `hooks.json`으로 복사합니다. 예시 Hook은 보안 경계나 완전한 명령 차단 도구가 아닙니다. MCP는 `.cursor/mcp.json.example`만 배포하며, 연결 프로필·비밀번호는 각자 PC에서 등록합니다.
