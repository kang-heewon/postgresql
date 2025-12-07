# PostgreSQL with pg_bigm for CloudNativePG

CloudNativePG(CNPG)용 PostgreSQL 이미지입니다. [pg_bigm](https://github.com/pgbigm/pg_bigm) 확장이 포함되어 있어 한국어/일본어 등 2-gram 기반 전문 검색을 지원합니다.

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

### 사용 가능한 태그

| 태그 | 설명 |
|------|------|
| `latest` | 최신 빌드 |
| `18` | PostgreSQL 18 최신 |
| `18-bigm` | pg_bigm 포함 명시 |
| `18-bigm-YYYYMMDD` | 날짜 기반 스냅샷 |
| `18.x.x` | 특정 릴리즈 버전 |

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
