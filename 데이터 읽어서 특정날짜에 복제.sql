INSERT INTO CID_CB_10MIN_STAT (
    STAT_TIME, CB, CID, SERVER_ID, SUCC_CNT, FAIL_CNT, TR_SUCC_CNT,
    TR_FAIL_CNT, FC_OVER_CNT, INVALID_FORMAT_CNT, INVALID_DEST_CNT, INVALID_CID_CNT
)
SELECT
    -- 기존 STAT_TIME에서 날짜를 변경 (예: 2024-11-29로 변경)
    CONCAT('2024-12-30', ' ', TIME(STAT_TIME)) AS STAT_TIME,
    CB,
    CID,
    SERVER_ID,
    SUCC_CNT,
    FAIL_CNT,
    TR_SUCC_CNT,
    TR_FAIL_CNT,
    FC_OVER_CNT,
    INVALID_FORMAT_CNT,
    INVALID_DEST_CNT,
    INVALID_CID_CNT
FROM CID_CB_HOUR_STAT
WHERE DATE(STAT_TIME) = '2024-11-28'; -- 기존 데이터 조건



-- 변수 설정
SET @startdate = '2025-01-01 00:00:00';  -- 시작 날짜
SET @cb = '114';
SET @cid = '0000';
-- 100만 회 반복문을 사용하여 데이터 삽입
SET @counter = 0;

WHILE @counter < 1000000 DO
    INSERT INTO CID_CB_MIN_STAT (
        STAT_TIME,
        CB,
        CID,
        SERVER_ID,
        SUCC_CNT,
        FAIL_CNT,
        TR_SUCC_CNT,
        TR_FAIL_CNT,
        FC_OVER_CNT,
        INVALID_FORMAT_CNT,
        INVALID_DEST_CNT,
        INVALID_CID_CNT
    )
    VALUES (
        DATE_ADD(@startdate, INTERVAL @counter SECOND ),  -- 1초씩 증가
        @cb,  -- 임의의 CB 값
        @cid,  -- 임의의 CID 값
        'BR',  -- 임의의 SERVER_ID 값
        FLOOR(RAND() * 101),                            -- 임의의 SUCC_CNT (0~100)
        FLOOR(RAND() * 101),                            -- 임의의 FAIL_CNT (0~100)
        FLOOR(RAND() * 101),                            -- 임의의 TR_SUCC_CNT (0~100)
        FLOOR(RAND() * 101),                            -- 임의의 TR_FAIL_CNT (0~100)
        FLOOR(RAND() * 101),                            -- 임의의 FC_OVER_CNT (0~100)
        FLOOR(RAND() * 101),                            -- 임의의 INVALID_FORMAT_CNT (0~100)
        FLOOR(RAND() * 101),                            -- 임의의 INVALID_DEST_CNT (0~100)
        FLOOR(RAND() * 101)                             -- 임의의 INVALID_CID_CNT (0~100)
    );
    SET @counter = @counter + 1;  -- 반복 횟수 증가
END WHILE;
