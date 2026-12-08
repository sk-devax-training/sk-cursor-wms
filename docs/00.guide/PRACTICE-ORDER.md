# WMS 실습 수행 순서와 환경 준비

Windows·Mac에서 Cursor로 실습 저장소의 루트 폴더를 열고 진행한다. 사전 준비는 [환경설정 가이드](https://app.notion.com/p/40630a7e09f081c19deff72ba7e9372f)를 따른다. JDK 21과 [DBeaver 개인 DB 접속](DB-CONNECT.md)을 확인하고, [PostgreSQL MCP](11-mcp.md)를 사용할 경우 같은 계정으로 조회해 본다. 접속 주소는 [환경 공지](https://app.notion.com/p/40530a7e09f081c2aaf0e0c485a78497), 실습 번호는 강사 안내를 확인한다.

## 1. 전체 수행 순서

| 순서 | 수행할 일 | 완료 확인 | 상세 안내 |
|---|---|---|---|
| 1 | `@analyst`로 요구사항 정리 | F1~F4 요구사항과 역할별 Task 작성 | [분석 프롬프트](#1-전체-수행-순서) |
| 2 | `@db-architect`로 개인 DB에 테이블 만들기 | 본인 DB에서 테이블 생성, 표준 점검 통과, 초기 데이터 조회 및 데이터 사전 완성 | [DB 실습](#2-개인-db에-테이블-만들기) |
| 3 | `@ui-designer` | 입고·출고·대시보드 UI 설계서 | [순차 개발 §4.3](08-sequential-dev.md) |
| 4 | `@backend-developer` | 백엔드 코드 생성, REQ §5 갱신 | [순차 개발 §4.4](08-sequential-dev.md) |
| 5 | **\[사전 미설치자만\]** Gradle Wrapper 확인 | `gradlew.bat --version`과 `help` 성공 | [Gradle 매뉴얼](13-gradle.md) |
| 6 | 백엔드 빌드·기동 | `bootRun` 기동, `/v3/api-docs` 200 | [백엔드 기동](13-gradle.md) |
| 7 | `@test-backend` | 정상·비정상 API 검증 결과 | [순차 개발 §4.5](08-sequential-dev.md) |
| 8 | `@frontend-developer` | Vue 화면 생성 | [순차 개발 §4.6](08-sequential-dev.md) |
| 9 | **\[실습 중 설치 권장\]** Live Server 설치와 실행 | 생성한 화면을 HTTP 주소로 열기 | [Live Server](12-live-server.md) |
| 10 | `@test-integration` | 화면 → API → DB 흐름 확인 | [순차 개발 §4.7](08-sequential-dev.md) |

**1단계 프롬프트** — Cursor의 Agent 채팅에 입력한다.

```txt
@analyst docs/01.analysis/01.rfp/wms_prd.md를 읽고 F1 입고, F2 출고, F3 대시보드, F4 상태 전이의 요구사항과 역할별 Task를 정리해 줘.
DB 설계에 필요한 업무 규칙과 강사에게 확인할 질문을 구분하고, 작성한 요구사항 문서와 DB Task의 파일 경로를 알려 줘. 여기서는 요구사항 분석까지만 진행해.
```

기본 실습을 마친 뒤에는 강사 안내에 따라 재고 흐름 추가 PRD로 진행한다. Git은 실습 자료 보관·배포에 사용한다.

## 2. 개인 DB에 테이블 만들기

1단계에서 만든 요구사항과 DB 작업 목록을 열고, 같은 Cursor 채팅에 아래 프롬프트를 입력하세요.

```txt
@db-architect 앞 단계의 F1~F4 요구사항과 DB 작업 목록, .cursor/rules/06-database.mdc를 읽어 줘.
입고·출고 주문과 상세 행, 상품, 상태 변경 이력의 관계를 database/docs/wms-model.md에 정리하고, 그 관계를 구현하는 PostgreSQL 17 테이블 생성 SQL을 database/schemas/wms_ddl.sql에 작성해 줘. wms 스키마의 키·제약·인덱스와 테이블·컬럼 설명을 포함해.
기존 파일이 있으면 변경할 부분부터 보여 줘. SQL 파일을 작성하면 주문 한 건에 여러 상품을 담는 방법과 상태 변경 이력을 보관하는 방법을 설명하고, DB에 적용하기 전에 내 확인을 기다려 줘.
```

**실행 전 확인** — 주문과 상세 행이 1:N으로 연결되는지, 허용되는 상태 변경 규칙과 실제 변경 이력이 구분되는지 확인하세요. 모호한 규칙은 강사와 정해 같은 SQL 파일에 반영하세요. 강사가 기준 모델을 제시했다면 차이도 확인하세요.

**개인 DB에 적용** — DBeaver 또는 MCP에서 아래 쿼리로 접속 대상을 확인하세요. 예를 들어 01번 학생이면 `wms01 / student01 / wms`가 나와야 합니다.

```sql
SELECT current_database(), current_user, current_schema();
```

본인 DB가 맞으면 DBeaver에서 검토한 `database/schemas/wms_ddl.sql`을 열어 실행하세요. MCP로 진행할 때는 같은 채팅에 아래 요청을 이어서 입력하세요.

```txt
본인 DB와 계정을 확인했어. wms 스키마의 기존 테이블을 확인하고, 비어 있으면 방금 검토한 wms_ddl.sql을 그대로 실행해 줘. 이미 테이블이 있으면 기존 구조와 차이만 알려 주고 멈춰 줘. 실행 후 생성된 테이블 목록을 보여 줘.
```

**완료 확인** — 강사가 `std_check.sql`로 생성된 테이블을 점검합니다. 위반이 있으면 해당 부분을 수정해 다시 검사하세요. 표준 위반이 0건이면 초기 데이터 SQL을 작성·검토해 적용하고, 조회 결과를 예상값과 대조한 뒤 데이터 사전을 갱신하세요.

세부 실습 순서는 [DB 실습 안내](../../database/README.md)의 Lab 0~3에서 확인하세요.

## 3. 개발과 실행 확인

- **3~4단계** — [순차 개발 매뉴얼](08-sequential-dev.md)의 §4.3~4.4를 따라 UI 설계서를 작성하고 백엔드를 구현한다.
- **5단계** — 사전 준비를 마치지 않은 경우, `backend`에서 Gradle Wrapper의 `--version`과 `help`를 실행해 JVM 21과 빌드 설정을 확인한다. [Gradle 매뉴얼](13-gradle.md)에 따라 `application.yml` 예제를 복사한다.
- **6단계** — [DB 접속 안내](DB-CONNECT.md)에 따라 `SPRING_DATASOURCE_*`를 설정한 터미널에서 백엔드를 빌드하고 기동한다.

Windows PowerShell:

```powershell
Set-Location backend
.\gradlew.bat build
.\gradlew.bat bootRun
```

macOS 터미널:

```bash
cd backend
./gradlew build
./gradlew bootRun
```

별도 터미널에서 `curl.exe -I http://localhost:8080/v3/api-docs`(Mac은 `curl -I`)로 HTTP 200을 확인하고 Swagger UI를 연다. 기동 터미널은 통합 테스트까지 열어 둔다.

- **7단계** — 정상·오류 입력으로 백엔드 API를 시험한다.
- **8~9단계** — Vue 화면을 구현한 뒤 [Live Server](12-live-server.md)로 연다. `frontend/js/api.js`의 API 주소와 실제 백엔드 주소를 맞춘다.
- **10단계** — 화면에서 목록을 조회하고 상태를 변경해 화면 → API → DB 흐름을 확인한다. API만 성공하면 브라우저 Network 탭과 CORS 설정을 확인한다. 실습 종료 시 기동 터미널에서 `Ctrl+C`를 누른다.

09번 자동 위임 실습은 별도 실습이다. 소스와 DB는 후속 과제에 사용하므로 그대로 둔다.

## 4. 운영 변경 대응 (2일차 추가 실습)

기본 실습에서 만든 F1 입고 기능에 연락처 → 담당자명 → 담당자 마스터 이관 순서로 변경을 적용한다. [운영 변경 대응 안내](10-change-request.md)에 따라 변경 영향을 검토한 뒤 진행한다.
