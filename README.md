# PostgreSQL with pg_bigm for CloudNativePG

CloudNativePG(CNPG)용 PostgreSQL 이미지입니다. [pg_bigm](https://github.com/pgbigm/pg_bigm) 확장이 포함되어 있어 한국어/일본어 등 2-gram 기반 전문 검색을 지원합니다.  
이 리포지토리는 두 가지 Docker 이미지를 제공합니다.
- CloudNativePG(CNPG) 운영 환경용: `Dockerfile`
- 로컬 단일 노드 개발용: `Dockerfile.local` + `docker-compose.local.yml`

## 이미지 정보

| 항목 | 값 |
|------|-----|
| Base Image | `ghcr.io/cloudnative-pg/postgresql:18-system-trixie` |
| PostgreSQL | 18 |
| pg_bigm | 1.2-20250903 |
| Architecture | `linux/amd64`, `linux/arm64` |

## 사용 방법

### 이미지 Pull

```bash
docker pull ghcr.io/kang-heewon/postgresql:latest
```

#### 로컬 개발용 이미지 Pull

```bash
docker pull ghcr.io/kang-heewon/postgresql-local:latest
```

### 사용 가능한 태그

| 태그 | 설명 | 이미지 |
|------|------|------|
| `latest` | 최신 빌드 | `ghcr.io/kang-heewon/postgresql` |
| `18` | PostgreSQL 18 최신 | `ghcr.io/kang-heewon/postgresql` |
| `18-bigm` | pg_bigm 포함 명시 | `ghcr.io/kang-heewon/postgresql` |
| `18-bigm-YYYYMMDD` | 날짜 기반 스냅샷 | `ghcr.io/kang-heewon/postgresql` |
| `18.x.x` | 특정 릴리즈 버전 | `ghcr.io/kang-heewon/postgresql` |
| `latest` | 최신 빌드 | `ghcr.io/kang-heewon/postgresql-local` |
| `18` | PostgreSQL 18 최신 | `ghcr.io/kang-heewon/postgresql-local` |
| `18-local` | 로컬 이미지 명시 | `ghcr.io/kang-heewon/postgresql-local` |
| `18.x.x` | 특정 릴리즈 버전 | `ghcr.io/kang-heewon/postgresql-local` |

### CloudNativePG Cluster

```yaml
apiVersion: postgresql.cnpg.io/v1
kind: Cluster
metadata:
  name: my-cluster
spec:
  instances: 3
  imageName: ghcr.io/kang-heewon/postgresql:18

  postgresql:
    shared_preload_libraries:
      - pg_bigm

  storage:
    size: 10Gi
```

### 로컬 Docker 이미지 (단일 노드)

로컬 개발/테스트 용도로 공식 `postgres` 이미지를 베이스로 한 변형(`Dockerfile.local`)을 제공합니다.

#### 빌드

```bash
docker build -f Dockerfile.local -t postgresql-bigm:local .
```

빌드 시 PostgreSQL/pg_bigm 버전을 바꾸고 싶다면 `--build-arg PG_VERSION=17 --build-arg PG_BIGM_VERSION=1.2-20250903` 처럼 전달하면 됩니다.

#### docker compose 실행

```bash
docker compose -f docker-compose.local.yml up -d
```

- 기본 포트는 `5432`, 사용자/비밀번호는 `postgres/postgres`, 기본 DB는 `app`입니다.
- `command`로 `shared_preload_libraries=pg_bigm`을 설정해 둔 상태입니다.
- 데이터는 `pgdata_local` 볼륨에 저장됩니다.

#### 단일 컨테이너로 바로 실행

```bash
docker run --rm -p 5432:5432 \
  -e POSTGRES_PASSWORD=postgres \
  postgresql-bigm:local \
  postgres -c shared_preload_libraries=pg_bigm
```

#### pg_bigm 활성화

컨테이너가 올라온 뒤 DB에서 확장을 생성합니다.

```bash
docker exec -it postgresql-bigm-local \
  psql -U postgres -d app -c "CREATE EXTENSION IF NOT EXISTS pg_bigm;"
```

### pg_bigm 확장 활성화

```sql
CREATE EXTENSION pg_bigm;
```

### pg_bigm 사용 예시

```sql
-- 테이블 생성
CREATE TABLE articles (
  id SERIAL PRIMARY KEY,
  title TEXT,
  content TEXT
);

-- pg_bigm 인덱스 생성
CREATE INDEX idx_articles_content ON articles USING gin (content gin_bigm_ops);

-- 전문 검색 (LIKE 검색이 인덱스를 활용)
SELECT * FROM articles WHERE content LIKE '%검색어%';

-- 유사도 검색
SELECT *, bigm_similarity(content, '검색어') AS similarity
FROM articles
WHERE content LIKE '%검색어%'
ORDER BY similarity DESC;
```

## 로컬 빌드

```bash
docker build -t postgresql-bigm:local .
```

## 라이선스

- PostgreSQL: [PostgreSQL License](https://www.postgresql.org/about/licence/)
- pg_bigm: [PostgreSQL License](https://github.com/pgbigm/pg_bigm/blob/master/LICENSE)
