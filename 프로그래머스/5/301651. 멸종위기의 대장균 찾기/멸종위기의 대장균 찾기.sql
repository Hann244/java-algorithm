-- 1. 재귀 CTE를 사용하여 개체별 세대를 구한다.
WITH RECURSIVE GENERATIONS AS (

    -- 시작 조건: 부모가 없는 개체는 1세대
    SELECT ID
         , PARENT_ID
         , 1 AS GENERATION
    FROM ECOLI_DATA
    WHERE PARENT_ID IS NULL

    UNION ALL

    -- 반복 조건: 부모의 세대에 1을 더한다.
    SELECT E.ID
         , E.PARENT_ID
         , G.GENERATION + 1
    FROM ECOLI_DATA E
    JOIN GENERATIONS G
        ON E.PARENT_ID = G.ID
)

-- 2. 자식이 없는 개체의 수를 구한다.
SELECT COUNT(*) AS COUNT
     , G.GENERATION
FROM GENERATIONS G

-- 현재 개체의 ID를 PARENT_ID로 가진
-- 다른 개체가 존재하지 않는 경우만 조회한다.
WHERE NOT EXISTS (
    SELECT 1
    FROM ECOLI_DATA E
    WHERE E.PARENT_ID = G.ID
)

-- 3. 세대별로 그룹화한다.
GROUP BY G.GENERATION

-- 4. 세대 오름차순으로 정렬한다.
ORDER BY G.GENERATION ASC;