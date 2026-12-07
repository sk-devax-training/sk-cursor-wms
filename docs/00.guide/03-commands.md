# 03. Commands — 슬래시 워크플로

> 환경 준비는 [실습 시작 안내](START-HERE.md)를 참고하세요.

## 1. Commands란

Commands는 채팅 입력창에서 `/`를 입력했을 때 목록에 나타나는 표준 작업 절차문이다. `.cursor/commands/` 폴더에 마크다운 파일을 두면 파일명이 곧 슬래시 커맨드 이름이 된다. 예를 들어 `create-api.md`를 만들면 채팅에서 `/create-api`로 호출할 수 있다.

Rules가 "무엇을 지켜야 하는지"를 정의한다면, Commands는 "어떤 순서로 실행하는지"를 정의한다. 팀원 누구나 같은 `/create-api`를 실행하면 동일한 절차, 동일한 산출물 경로, 동일한 품질 기준으로 작업이 시작된다.

## 2. 파일 형식

각 커맨드 파일은 일반 마크다운이며, 상단에 HTML 주석으로 사용법과 목적을 명시한다. 본문에는 에이전트가 따라야 할 절차, 입력 경로, 산출물, 주의사항을 작성한다.

```
<!--
[사용법] Agent 입력창에서 /커맨드명 입력 후 실행
[목적] 이 커맨드가 하는 일 한 줄 요약
-->

# 제목

절차 및 지침 본문
```

Rules(`.mdc`)와 달리 YAML 프론트매터가 아닌 HTML 주석을 사용하는 점에 주의한다.

## 3. 프로젝트에 구성된 Commands

`.cursor/commands/` 폴더에 6개의 커맨드 파일이 제공되어 있다.

### 3.1 `create-api.md` — `/create-api`

새 API 엔드포인트에 필요한 백엔드 파일 4종을 한번에 생성하는 커맨드다. 도메인명을 지정하면 Controller, Service, Mapper 인터페이스, MyBatis XML을 프로젝트 Rules에 맞춰 생성하고, 빌드까지 실행하여 컴파일 오류가 없는지 확인한다.

생성 파일은 다음과 같다.


| 계층           | 경로                                                                        |
| ------------ | ------------------------------------------------------------------------- |
| Controller   | `backend/src/main/java/com/execnt/wms/controller/{Domain}Controller.java` |
| Service      | `backend/src/main/java/com/execnt/wms/service/{Domain}Service.java`       |
| Mapper 인터페이스 | `backend/src/main/java/com/execnt/wms/mapper/{Domain}Mapper.java`         |
| MyBatis XML  | `backend/src/main/resources/mapper/{Domain}Mapper.xml`                    |


### 3.2 `create-view.md` — `/create-view`

새 화면 HTML 파일을 템플릿 기반으로 생성하는 커맨드다. Vue 3 CDN + Element Plus + Tailwind CSS 임포트, `el-table` 기반 목록(검색 필터 포함), 상태별 `el-tag` 색상 구분, 상세 보기 `el-dialog`, API 연동(`js/api.js` 사용), 에러 처리(`ElMessage.error`)를 포함한다. 기존 화면 파일이 있으면 동일한 패턴을 따른다.

### 3.3 `code-review.md` — `/code-review`

변경된 파일에 대해 프로젝트 규칙 기반 코드 리뷰를 수행하는 커맨드다. 체크 항목은 다음과 같다.


| 관점         | 확인 내용                               |
| ---------- | ----------------------------------- |
| Controller | 비즈니스 로직이 들어가지 않았는가                  |
| Service    | `@Service` 어노테이션이 있는가               |
| 상태 전이      | `StatusTransitionService`를 통해 검증하는가 |
| SQL 분리     | SQL이 Java 소스에 직접 작성되지 않았는가          |
| MyBatis    | XML 네이밍이 규칙을 따르는가                   |
| 에러 처리      | 누락되지 않았는가                           |
| 프론트엔드      | API 에러 시 사용자 피드백이 있는가               |


문제 발견 시 파일명, 라인, 위반 내용, 수정 제안을 정리한다.

### 3.4 `run-sql-check.md` — `/run-sql-check`

`database/` 디렉터리의 SQL 파일 품질을 점검하는 커맨드다. `06-database.mdc` 표준(대리키 `{테이블}_id`, 명명, COMMENT) 준수, 컬럼명 `snake_case` 준수, 공통 컬럼(`created_at`, `updated_at`, `created_by`, `updated_by`) 누락 여부, `DROP TABLE IF EXISTS` 사용 여부, INSERT 시 컬럼명 명시 여부, 실행 순서(`schemas/wms_ddl` → `seeds/seed_common_code` → `seed_master` → `seed_transition_rule` → `seed_sample_order`) 정합성, `database/tools/std_check.sql` 실행 결과(위반 0 = PASS)를 확인한다.

### 3.5 `git-commit.md` — `/git-commit`

변경사항을 확인하고 Conventional Commits 형식으로 커밋하는 커맨드다. `git diff --stat`으로 변경 파일 목록 확인, `git diff`로 내용 파악, 타입별(`feat`, `fix`, `refactor`, `docs`, `chore`) 커밋 메시지 생성, 한국어 본문 작성, `git add .` + `git commit` 실행 순서로 진행한다. Git 없이 ZIP으로 받은 경우에는 쓰지 않는다.

### 3.6 `update-rule.md` — `/update-rule`

현재 대화에서 결과물이 기대와 달랐을 때 원인이 된 Rule을 찾아 고치는 커맨드다. 세션 분석(문제점·원인 Rule·개선 방향) → `.cursor/rules/` 7개 파일 중 관련 Rule 확인 → 현재 내용과 수정안·수정 이유 제시 → 사용자 승인 후 반영 순서로 진행한다. 수정안은 `00-rule-authoring.mdc`의 작성 기준을 따르며, 승인 전에는 Rule 파일을 바꾸지 않는다. 실습은 `10-change-request.md` 6절에서 한다.

### 요약 표


| 파일                 | 커맨드              | 역할                      |
| ------------------ | ---------------- | ----------------------- |
| `create-api.md`    | `/create-api`    | 도메인별 백엔드 4개 파일 일괄 생성    |
| `create-view.md`   | `/create-view`   | 화면 HTML 템플릿 생성          |
| `code-review.md`   | `/code-review`   | 프로젝트 규칙 기반 코드 리뷰        |
| `run-sql-check.md` | `/run-sql-check` | SQL 파일 품질 점검            |
| `git-commit.md`    | `/git-commit`    | Conventional Commits 커밋 |
| `update-rule.md`   | `/update-rule`   | 세션 분석 기반 Rule 수정·추가 |


## 4. 실습 — `/run-sql-check` 동작 확인

커맨드의 동작을 직접 체험한다. `/run-sql-check`는 별도 입력값 없이 `database/` 폴더를 스캔하므로 테스트에 적합하다.

### 4.1 커맨드 목록 확인

채팅 입력창에 `/`를 입력하여 위 6개 커맨드가 자동완성 목록에 나타나는지 확인한다. 목록에 보이지 않으면 `.cursor/commands/` 경로에 파일이 정확히 위치하는지 점검한다.

### 4.2 테스트용 SQL 파일 생성

`database/schemas/` 폴더에 아래 내용으로 `99_test_bad.sql` 파일을 만든다. 이 파일은 `/run-sql-check`가 검출해야 할 위반 사항을 의도적으로 포함하고 있다.

```sql
-- 위반 1: PK가 {테이블}_id 가 아니고 BIGSERIAL 사용
CREATE TABLE order_header (
    id BIGSERIAL PRIMARY KEY,
    -- 위반 2: camelCase 컬럼명
    orderNo VARCHAR(50),
    orderDate DATE,
    -- 위반 3: 공통 컬럼 누락 (created_at, updated_at, created_by, updated_by 없음)
    status VARCHAR(20)
);

-- 위반 4: 한 단어 테이블명·컬럼명, TIMESTAMP(타임존 없음), COMMENT 없음
CREATE TABLE temp (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100),
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    created_by VARCHAR(50),
    updated_by VARCHAR(50)
);

-- 위반 5: INSERT 시 컬럼명 미명시
INSERT INTO temp VALUES (1, '테스트', NOW(), NOW(), 'system', 'system');
```

### 4.3 커맨드 실행

채팅에서 `/run-sql-check`를 실행한다. 에이전트가 `database/` 폴더를 스캔하여 `99_test_bad.sql`에서 다음과 같은 위반을 보고하는지 확인한다.


| 예상 위반         | 내용                                                 |
| ------------- | -------------------------------------------------- |
| PK 규칙 위반      | `id BIGSERIAL` → `order_header_id BIGINT GENERATED BY DEFAULT AS IDENTITY` |
| camelCase     | `orderNo` → `order_no`, `orderDate` → `order_date` |
| 공통 컬럼 누락      | `order_header`에 `created_at` 등 4개 컬럼 없음            |
| 명명·타입 위반    | `temp`·`name` 한 단어, `TIMESTAMP` → `TIMESTAMPTZ`, COMMENT 없음 |
| INSERT 컬럼 미명시 | `INSERT INTO temp VALUES (...)` → 컬럼 목록 필요    |


위반 항목이 파일명, 위치, 수정 제안과 함께 정리되면 커맨드가 정상 동작하는 것이다.

### 4.4 테스트 파일 삭제

확인이 끝나면 테스트 파일을 삭제한다.

```
database/schemas/99_test_bad.sql 삭제
```

이 파일은 실습 확인 용도이므로 반드시 삭제하여 이후 단계에서 실제 SQL 점검 시 노이즈가 되지 않도록 한다.

## 5. 완료 기준

- `.cursor/commands/`에 6개 `.md` 파일이 있다.
- 채팅에서 `/` 입력 시 6개 커맨드가 후보로 나타남을 확인했다
- `/run-sql-check`를 실행하여 테스트 SQL의 위반 사항이 검출되는 것을 확인했다
- 테스트용 `99_test_bad.sql` 파일을 삭제했다

## 6. 핵심 포인트

Commands는 "팀이 공유하는 표준 버튼"이다. 내용이 길어지면 절차 자체는 Commands에 두고, 상세한 형식·패턴은 Skills로 분리한다. Commands가 "무엇을 할지"를 열면, Skills가 "어떤 형식으로 쓸지"를 잡아준다.



→ 다음: [04-skills.md](04-skills.md)
