/*국사[전체], 사업자CID[전체]*/
WITH RECURSIVE TimeRange AS (
    SELECT :startDate AS dateTime
    UNION ALL
    SELECT DATE_ADD(dateTime, INTERVAL 1 DAY )
    FROM TimeRange
    WHERE dateTime < :endDate
),
TotalFcOverCnt AS (
    SELECT SUM(FC_OVER_CNT) AS total_fc_over_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
),
InvalidFormatCnt AS (
    SELECT SUM(INVALID_FORMAT_CNT) AS total_invalid_format_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
),
InvalidDestCnt AS (
    SELECT SUM(INVALID_DEST_CNT) AS total_invalid_dest_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
),
InvalidCidCnt AS (
    SELECT SUM(INVALID_CID_CNT) AS total_invalid_cid_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
)
SELECT
    dateTime,
    stat_time_group,
    cid,
    serverId,
    server_id_total,
    succ_cnt_total,
    fail_cnt_total,
    tr_succ_cnt_total,
    tr_fail_cnt_total,
    fc_over_cnt_total,
    (fc_over_cnt_total / total_fc_over_cnt) * 100 AS fc_over_cnt_percentage,
    invalid_format_cnt_total,
    (invalid_format_cnt_total / total_invalid_format_cnt) * 100 AS invalid_format_cnt_percentage,
    invalid_dest_cnt_total,
    (invalid_dest_cnt_total / total_invalid_dest_cnt) * 100 AS invalid_dest_cnt_percentage,
    invalid_cid_cnt_total,
    (invalid_cid_cnt_total / total_invalid_cid_cnt) * 100 AS invalid_cid_cnt_percentage,
    base_time,
    past_time,
    past_cid,
    past_serverId,
    past_server_id_total,
    past_succ_cnt_total,
    past_fail_cnt_total,
    past_tr_succ_cnt_total,
    past_tr_fail_cnt_total,
    past_fc_over_cnt_total,
    past_invalid_format_cnt_total,
    past_invalid_dest_cnt_total,
    past_invalid_cid_cnt_total
FROM TimeRange AS timeline
LEFT OUTER JOIN (
    SELECT CONCAT(DATE_FORMAT(result_group.STAT_TIME, '%Y-%m-%d'), ' 00:00:00') AS stat_time_group,
           result_group.CID as cid,
           result_group.SERVER_ID as serverId,
           SUM(result_group.SERVER_ID) as server_id_total,
           SUM(result_group.SUCC_CNT) as succ_cnt_total,
           SUM(result_group.FAIL_CNT) as fail_cnt_total,
           SUM(result_group.TR_SUCC_CNT) as tr_succ_cnt_total,
           SUM(result_group.TR_FAIL_CNT) as tr_fail_cnt_total,
           SUM(result_group.FC_OVER_CNT) as fc_over_cnt_total,
           SUM(result_group.INVALID_FORMAT_CNT) as invalid_format_cnt_total,
           SUM(result_group.INVALID_DEST_CNT) as invalid_dest_cnt_total,
           SUM(result_group.INVALID_CID_CNT) as invalid_cid_cnt_total
    FROM (
        SELECT *
        FROM CID_CB_DAY_STAT statData
        WHERE STAT_TIME BETWEEN :startDate AND :endDate
    ) as result_group
    GROUP BY stat_time_group
) as originData
ON timeline.dateTime = originData.stat_time_group
LEFT OUTER JOIN (SELECT
                CONCAT(DATE_FORMAT(DATE_ADD(result_group.STAT_TIME, INTERVAL :pastWeek WEEK), '%Y-%m-%d'), ' 00:00:00') AS base_time,  -- 날짜를 00:00:00으로 맞추기
        CONCAT(DATE_FORMAT(result_group.STAT_TIME, '%Y-%m-%d'), ' 00:00:00') AS past_time,  -- 날짜를 00:00:00으로 맞추기
                result_group.CID as past_cid,
                result_group.SERVER_ID as past_serverId,
                SUM(result_group.SERVER_ID) as past_server_id_total,
                SUM(result_group.SUCC_CNT) as past_succ_cnt_total,
                SUM(result_group.FAIL_CNT) as past_fail_cnt_total,
                SUM(result_group.TR_SUCC_CNT) as past_tr_succ_cnt_total,
                SUM(result_group.TR_FAIL_CNT) as past_tr_fail_cnt_total,
                SUM(result_group.FC_OVER_CNT) as past_fc_over_cnt_total,
                SUM(result_group.INVALID_FORMAT_CNT) as past_invalid_format_cnt_total,
                SUM(result_group.INVALID_DEST_CNT) as past_invalid_dest_cnt_total,
                SUM(result_group.INVALID_CID_CNT)  as past_invalid_cid_cnt_total
            FROM(SELECT * FROM CID_CB_DAY_STAT statData WHERE STAT_TIME BETWEEN DATE_SUB(:startDate, INTERVAL :pastWeek WEEK) AND DATE_SUB(:endDate, INTERVAL :pastWeek WEEK)) as result_group
            GROUP BY base_time) as pastData
ON timeline.dateTime = pastData.base_time
JOIN TotalFcOverCnt
JOIN InvalidFormatCnt
JOIN InvalidCidCnt
JOIN InvalidDestCnt
; -- 다음날 00:00:00 제외


/*국사[전체], 사업자CID[선택]*/
WITH RECURSIVE TimeRange AS (
    SELECT :startDate AS dateTime
    UNION ALL
    SELECT DATE_ADD(dateTime, INTERVAL 1 DAY )
    FROM TimeRange
    WHERE dateTime < :endDate
),
TotalFcOverCnt AS (
    SELECT SUM(FC_OVER_CNT) AS total_fc_over_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
),
InvalidFormatCnt AS (
    SELECT SUM(INVALID_FORMAT_CNT) AS total_invalid_format_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
),
InvalidDestCnt AS (
    SELECT SUM(INVALID_DEST_CNT) AS total_invalid_dest_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
),
InvalidCidCnt AS (
    SELECT SUM(INVALID_CID_CNT) AS total_invalid_cid_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
)
SELECT
    dateTime,
    stat_time_group,
    cid,
    serverId,
    server_id_total,
    succ_cnt_total,
    fail_cnt_total,
    tr_succ_cnt_total,
    tr_fail_cnt_total,
    fc_over_cnt_total,
    (fc_over_cnt_total / total_fc_over_cnt) * 100 AS fc_over_cnt_percentage,
    invalid_format_cnt_total,
    (invalid_format_cnt_total / total_invalid_format_cnt) * 100 AS invalid_format_cnt_percentage,
    invalid_dest_cnt_total,
    (invalid_dest_cnt_total / total_invalid_dest_cnt) * 100 AS invalid_dest_cnt_percentage,
    invalid_cid_cnt_total,
    (invalid_cid_cnt_total / total_invalid_cid_cnt) * 100 AS invalid_cid_cnt_percentage,
    base_time,
    past_time,
    past_cid,
    past_serverId,
    past_server_id_total,
    past_succ_cnt_total,
    past_fail_cnt_total,
    past_tr_succ_cnt_total,
    past_tr_fail_cnt_total,
    past_fc_over_cnt_total,
    past_invalid_format_cnt_total,
    past_invalid_dest_cnt_total,
    past_invalid_cid_cnt_total
FROM TimeRange AS timeline
LEFT OUTER JOIN (
   SELECT CONCAT(DATE_FORMAT(result_group.STAT_TIME, '%Y-%m-%d'), ' 00:00:00') AS stat_time_group,
           result_group.CID as cid,
           result_group.SERVER_ID as serverId,
           SUM(result_group.SERVER_ID) as server_id_total,
           SUM(result_group.SUCC_CNT) as succ_cnt_total,
           SUM(result_group.FAIL_CNT) as fail_cnt_total,
           SUM(result_group.TR_SUCC_CNT) as tr_succ_cnt_total,
           SUM(result_group.TR_FAIL_CNT) as tr_fail_cnt_total,
           SUM(result_group.FC_OVER_CNT) as fc_over_cnt_total,
           SUM(result_group.INVALID_FORMAT_CNT) as invalid_format_cnt_total,
           SUM(result_group.INVALID_DEST_CNT) as invalid_dest_cnt_total,
           SUM(result_group.INVALID_CID_CNT) as invalid_cid_cnt_total
    FROM (
        SELECT *
        FROM CID_CB_DAY_STAT statData
        WHERE STAT_TIME BETWEEN :startDate AND :endDate
          AND CID = :cid  -- cid 값을 인자로 필터링
    ) as result_group
    GROUP BY stat_time_group
) as originData
ON timeline.dateTime = originData.stat_time_group
LEFT OUTER JOIN (
    SELECT
        CONCAT(DATE_FORMAT(DATE_ADD(result_group.STAT_TIME, INTERVAL :pastWeek WEEK), '%Y-%m-%d'), ' 00:00:00') AS base_time,  -- 날짜를 00:00:00으로 맞추기
        CONCAT(DATE_FORMAT(result_group.STAT_TIME, '%Y-%m-%d'), ' 00:00:00') AS past_time,  -- 날짜를 00:00:00으로 맞추기
                result_group.CID as past_cid,
                result_group.SERVER_ID as past_serverId,
                SUM(result_group.SERVER_ID) as past_server_id_total,
                SUM(result_group.SUCC_CNT) as past_succ_cnt_total,
                SUM(result_group.FAIL_CNT) as past_fail_cnt_total,
                SUM(result_group.TR_SUCC_CNT) as past_tr_succ_cnt_total,
                SUM(result_group.TR_FAIL_CNT) as past_tr_fail_cnt_total,
                SUM(result_group.FC_OVER_CNT) as past_fc_over_cnt_total,
                SUM(result_group.INVALID_FORMAT_CNT) as past_invalid_format_cnt_total,
                SUM(result_group.INVALID_DEST_CNT) as past_invalid_dest_cnt_total,
                SUM(result_group.INVALID_CID_CNT)  as past_invalid_cid_cnt_total
    FROM (
        SELECT *
        FROM CID_CB_DAY_STAT statData
        WHERE STAT_TIME BETWEEN DATE_SUB(:startDate, INTERVAL :pastWeek WEEK) AND DATE_SUB(:endDate, INTERVAL :pastWeek WEEK)
          AND CID = :cid  -- cid 값을 인자로 필터링
    ) as result_group
    GROUP BY base_time
) as pastData
ON timeline.dateTime = pastData.base_time
JOIN TotalFcOverCnt
JOIN InvalidFormatCnt
JOIN InvalidCidCnt
JOIN InvalidDestCnt
;

/*국사[선택], 사업자CID[전체]*/
WITH RECURSIVE TimeRange AS (
    SELECT :startDate AS dateTime
    UNION ALL
    SELECT DATE_ADD(dateTime, INTERVAL 1 DAY )
    FROM TimeRange
    WHERE dateTime < :endDate
),
TotalFcOverCnt AS (
    SELECT SUM(FC_OVER_CNT) AS total_fc_over_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
),
InvalidFormatCnt AS (
    SELECT SUM(INVALID_FORMAT_CNT) AS total_invalid_format_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
),
InvalidDestCnt AS (
    SELECT SUM(INVALID_DEST_CNT) AS total_invalid_dest_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
),
InvalidCidCnt AS (
    SELECT SUM(INVALID_CID_CNT) AS total_invalid_cid_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
)
SELECT
    dateTime,
    stat_time_group,
    cid,
    serverId,
    server_id_total,
    succ_cnt_total,
    fail_cnt_total,
    tr_succ_cnt_total,
    tr_fail_cnt_total,
    fc_over_cnt_total,
    (fc_over_cnt_total / total_fc_over_cnt) * 100 AS fc_over_cnt_percentage,
    invalid_format_cnt_total,
    (invalid_format_cnt_total / total_invalid_format_cnt) * 100 AS invalid_format_cnt_percentage,
    invalid_dest_cnt_total,
    (invalid_dest_cnt_total / total_invalid_dest_cnt) * 100 AS invalid_dest_cnt_percentage,
    invalid_cid_cnt_total,
    (invalid_cid_cnt_total / total_invalid_cid_cnt) * 100 AS invalid_cid_cnt_percentage,
    base_time,
    past_time,
    past_cid,
    past_serverId,
    past_server_id_total,
    past_succ_cnt_total,
    past_fail_cnt_total,
    past_tr_succ_cnt_total,
    past_tr_fail_cnt_total,
    past_fc_over_cnt_total,
    past_invalid_format_cnt_total,
    past_invalid_dest_cnt_total,
    past_invalid_cid_cnt_total
FROM TimeRange AS timeline
LEFT OUTER JOIN (
    SELECT CONCAT(DATE_FORMAT(result_group.STAT_TIME, '%Y-%m-%d'), ' 00:00:00') AS stat_time_group,
           result_group.CID as cid,
           result_group.SERVER_ID as serverId,
           SUM(result_group.SERVER_ID) as server_id_total,
           SUM(result_group.SUCC_CNT) as succ_cnt_total,
           SUM(result_group.FAIL_CNT) as fail_cnt_total,
           SUM(result_group.TR_SUCC_CNT) as tr_succ_cnt_total,
           SUM(result_group.TR_FAIL_CNT) as tr_fail_cnt_total,
           SUM(result_group.FC_OVER_CNT) as fc_over_cnt_total,
           SUM(result_group.INVALID_FORMAT_CNT) as invalid_format_cnt_total,
           SUM(result_group.INVALID_DEST_CNT) as invalid_dest_cnt_total,
           SUM(result_group.INVALID_CID_CNT) as invalid_cid_cnt_total
    FROM (
        SELECT *
        FROM CID_CB_DAY_STAT statData
        WHERE STAT_TIME BETWEEN :startDate AND :endDate
          AND SERVER_ID = :serverId  -- cid 값을 인자로 필터링
          AND CB
    ) as result_group
    GROUP BY stat_time_group
) as originData
ON timeline.dateTime = originData.stat_time_group
LEFT OUTER JOIN (
    SELECT
        CONCAT(DATE_FORMAT(DATE_ADD(result_group.STAT_TIME, INTERVAL :pastWeek WEEK), '%Y-%m-%d'), ' 00:00:00') AS base_time,  -- 날짜를 00:00:00으로 맞추기
        CONCAT(DATE_FORMAT(result_group.STAT_TIME, '%Y-%m-%d'), ' 00:00:00') AS past_time,  -- 날짜를 00:00:00으로 맞추기
                result_group.CID as past_cid,
                result_group.SERVER_ID as past_serverId,
                SUM(result_group.SERVER_ID) as past_server_id_total,
                SUM(result_group.SUCC_CNT) as past_succ_cnt_total,
                SUM(result_group.FAIL_CNT) as past_fail_cnt_total,
                SUM(result_group.TR_SUCC_CNT) as past_tr_succ_cnt_total,
                SUM(result_group.TR_FAIL_CNT) as past_tr_fail_cnt_total,
                SUM(result_group.FC_OVER_CNT) as past_fc_over_cnt_total,
                SUM(result_group.INVALID_FORMAT_CNT) as past_invalid_format_cnt_total,
                SUM(result_group.INVALID_DEST_CNT) as past_invalid_dest_cnt_total,
                SUM(result_group.INVALID_CID_CNT)  as past_invalid_cid_cnt_total
    FROM (
        SELECT *
        FROM CID_CB_DAY_STAT statData
        WHERE STAT_TIME BETWEEN DATE_SUB(:startDate, INTERVAL :pastWeek WEEK) AND DATE_SUB(:endDate, INTERVAL :pastWeek WEEK)
          AND SERVER_ID = :serverId  -- cid 값을 인자로 필터링
    ) as result_group
    GROUP BY base_time
) as pastData
ON timeline.dateTime = pastData.base_time
JOIN TotalFcOverCnt
JOIN InvalidFormatCnt
JOIN InvalidCidCnt
JOIN InvalidDestCnt
;


/*국사[선택], 사업자CID[선택]*/
WITH RECURSIVE TimeRange AS (
    SELECT :startDate AS dateTime
    UNION ALL
    SELECT DATE_ADD(dateTime, INTERVAL 1 DAY )
    FROM TimeRange
    WHERE dateTime < :endDate
),
TotalFcOverCnt AS (
    SELECT SUM(FC_OVER_CNT) AS total_fc_over_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
),
InvalidFormatCnt AS (
    SELECT SUM(INVALID_FORMAT_CNT) AS total_invalid_format_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
),
InvalidDestCnt AS (
    SELECT SUM(INVALID_DEST_CNT) AS total_invalid_dest_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
),
InvalidCidCnt AS (
    SELECT SUM(INVALID_CID_CNT) AS total_invalid_cid_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
)
SELECT
    dateTime,
    stat_time_group,
    cid,
    serverId,
    server_id_total,
    succ_cnt_total,
    fail_cnt_total,
    tr_succ_cnt_total,
    tr_fail_cnt_total,
    fc_over_cnt_total,
    (fc_over_cnt_total / total_fc_over_cnt) * 100 AS fc_over_cnt_percentage,
    invalid_format_cnt_total,
    (invalid_format_cnt_total / total_invalid_format_cnt) * 100 AS invalid_format_cnt_percentage,
    invalid_dest_cnt_total,
    (invalid_dest_cnt_total / total_invalid_dest_cnt) * 100 AS invalid_dest_cnt_percentage,
    invalid_cid_cnt_total,
    (invalid_cid_cnt_total / total_invalid_cid_cnt) * 100 AS invalid_cid_cnt_percentage,
    base_time,
    past_time,
    past_cid,
    past_serverId,
    past_server_id_total,
    past_succ_cnt_total,
    past_fail_cnt_total,
    past_tr_succ_cnt_total,
    past_tr_fail_cnt_total,
    past_fc_over_cnt_total,
    past_invalid_format_cnt_total,
    past_invalid_dest_cnt_total,
    past_invalid_cid_cnt_total
FROM TimeRange AS timeline
LEFT OUTER JOIN (
    SELECT CONCAT(DATE_FORMAT(result_group.STAT_TIME, '%Y-%m-%d'), ' 00:00:00') AS stat_time_group,
           result_group.CID as cid,
           result_group.SERVER_ID as serverId,
           SUM(result_group.SERVER_ID) as server_id_total,
           SUM(result_group.SUCC_CNT) as succ_cnt_total,
           SUM(result_group.FAIL_CNT) as fail_cnt_total,
           SUM(result_group.TR_SUCC_CNT) as tr_succ_cnt_total,
           SUM(result_group.TR_FAIL_CNT) as tr_fail_cnt_total,
           SUM(result_group.FC_OVER_CNT) as fc_over_cnt_total,
           SUM(result_group.INVALID_FORMAT_CNT) as invalid_format_cnt_total,
           SUM(result_group.INVALID_DEST_CNT) as invalid_dest_cnt_total,
           SUM(result_group.INVALID_CID_CNT) as invalid_cid_cnt_total
    FROM (
        SELECT *
        FROM CID_CB_DAY_STAT statData
        WHERE STAT_TIME BETWEEN :startDate AND :endDate
          AND SERVER_ID = :serverId  -- cid 값을 인자로 필터링
        AND CID = :cid
    ) as result_group
    GROUP BY stat_time_group
) as originData
ON timeline.dateTime = originData.stat_time_group
LEFT OUTER JOIN (
    SELECT
        CONCAT(DATE_FORMAT(DATE_ADD(result_group.STAT_TIME, INTERVAL :pastWeek WEEK), '%Y-%m-%d'), ' 00:00:00') AS base_time,  -- 날짜를 00:00:00으로 맞추기
        CONCAT(DATE_FORMAT(result_group.STAT_TIME, '%Y-%m-%d'), ' 00:00:00') AS past_time,  -- 날짜를 00:00:00으로 맞추기
                result_group.CID as past_cid,
                result_group.SERVER_ID as past_serverId,
                SUM(result_group.SERVER_ID) as past_server_id_total,
                SUM(result_group.SUCC_CNT) as past_succ_cnt_total,
                SUM(result_group.FAIL_CNT) as past_fail_cnt_total,
                SUM(result_group.TR_SUCC_CNT) as past_tr_succ_cnt_total,
                SUM(result_group.TR_FAIL_CNT) as past_tr_fail_cnt_total,
                SUM(result_group.FC_OVER_CNT) as past_fc_over_cnt_total,
                SUM(result_group.INVALID_FORMAT_CNT) as past_invalid_format_cnt_total,
                SUM(result_group.INVALID_DEST_CNT) as past_invalid_dest_cnt_total,
                SUM(result_group.INVALID_CID_CNT)  as past_invalid_cid_cnt_total
    FROM (
        SELECT *
        FROM CID_CB_DAY_STAT statData
        WHERE STAT_TIME BETWEEN DATE_SUB(:startDate, INTERVAL :pastWeek WEEK) AND DATE_SUB(:endDate, INTERVAL :pastWeek WEEK)
          AND SERVER_ID = :serverId  -- cid 값을 인자로 필터링
          AND CID = :cid
    ) as result_group
    GROUP BY base_time
) as pastData
ON timeline.dateTime = pastData.base_time
JOIN TotalFcOverCnt
JOIN InvalidFormatCnt
JOIN InvalidCidCnt
JOIN InvalidDestCnt
;

/*국사[전체], 사업자그룹[전체]*/
WITH RECURSIVE TimeRange AS (
    SELECT :startDate AS dateTime
    UNION ALL
    SELECT DATE_ADD(dateTime, INTERVAL 10 MINUTE)
    FROM TimeRange
    WHERE dateTime < :endDate
),
TotalFcOverCnt AS (
    SELECT SUM(FC_OVER_CNT) AS total_fc_over_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
),
InvalidFormatCnt AS (
    SELECT SUM(INVALID_FORMAT_CNT) AS total_invalid_format_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
),
InvalidDestCnt AS (
    SELECT SUM(INVALID_DEST_CNT) AS total_invalid_dest_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
),
InvalidCidCnt AS (
    SELECT SUM(INVALID_CID_CNT) AS total_invalid_cid_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
)
SELECT
    dateTime,
    stat_time_group,
    cid,
    serverId,
    server_id_total,
    succ_cnt_total,
    fail_cnt_total,
    tr_succ_cnt_total,
    tr_fail_cnt_total,
    fc_over_cnt_total,
    (fc_over_cnt_total / total_fc_over_cnt) * 100 AS fc_over_cnt_percentage,
    invalid_format_cnt_total,
    (invalid_format_cnt_total / total_invalid_format_cnt) * 100 AS invalid_format_cnt_percentage,
    invalid_dest_cnt_total,
    (invalid_dest_cnt_total / total_invalid_dest_cnt) * 100 AS invalid_dest_cnt_percentage,
    invalid_cid_cnt_total,
    (invalid_cid_cnt_total / total_invalid_cid_cnt) * 100 AS invalid_cid_cnt_percentage,
    base_time,
    past_time,
    past_cid,
    past_serverId,
    past_server_id_total,
    past_succ_cnt_total,
    past_fail_cnt_total,
    past_tr_succ_cnt_total,
    past_tr_fail_cnt_total,
    past_fc_over_cnt_total,
    past_invalid_format_cnt_total,
    past_invalid_dest_cnt_total,
    past_invalid_cid_cnt_total
FROM TimeRange AS timeline
LEFT OUTER JOIN (
    SELECT CONCAT(DATE_FORMAT(result_group.STAT_TIME, '%Y-%m-%d %H:'), LPAD(FLOOR(MINUTE(result_group.STAT_TIME) / 10) * 10, 2, '0'), ':00') AS stat_time_group,
           result_group.CID as cid,
           result_group.SERVER_ID as serverId,
           SUM(result_group.SERVER_ID) as server_id_total,
           SUM(result_group.SUCC_CNT) as succ_cnt_total,
           SUM(result_group.FAIL_CNT) as fail_cnt_total,
           SUM(result_group.TR_SUCC_CNT) as tr_succ_cnt_total,
           SUM(result_group.TR_FAIL_CNT) as tr_fail_cnt_total,
           SUM(result_group.FC_OVER_CNT) as fc_over_cnt_total,
           SUM(result_group.INVALID_FORMAT_CNT) as invalid_format_cnt_total,
           SUM(result_group.INVALID_DEST_CNT) as invalid_dest_cnt_total,
           SUM(result_group.INVALID_CID_CNT) as invalid_cid_cnt_total
      FROM(
                     select CID,COMPANY_GROUP, COMPANY, SERVER_ID, STAT_TIME, CB, SUCC_CNT, FAIL_CNT, TR_SUCC_CNT, TR_FAIL_CNT, FC_OVER_CNT, INVALID_FORMAT_CNT, INVALID_DEST_CNT, INVALID_CID_CNT from
                         (select cbc.CP_CID, cbcg.COMPANY_GROUP, cbcg.COMPANY from CID_BY_COMPANY cbc
                                                  join VVISDB_VM.CID_BY_COMPANY_GROUP cbcg /*ON cbcg.COMPANY_GROUP = :comGroup AND cbcg.COMPANY = :com AND cbcg.SERVER_ID = :serverId*/
                                                                        where cbc.SERVER_ID = cbcg.SERVER_ID AND cbc.COMPANY = cbcg.COMPANY) as cidByCompanyGroups
                                join CID_CB_DAY_STAT dayStatData on STAT_TIME BETWEEN :startDate AND :endDate
                                where dayStatData.CID in(cidByCompanyGroups.CP_CID)) as result_group
    GROUP BY stat_time_group
) as originData
ON timeline.dateTime = originData.stat_time_group
LEFT OUTER JOIN (
    SELECT
        CONCAT(DATE_FORMAT(DATE_ADD(result_group.STAT_TIME, INTERVAL :pastWeek WEEK), '%Y-%m-%d %H:'), LPAD(FLOOR(MINUTE(DATE_ADD(result_group.STAT_TIME, INTERVAL :pastWeek WEEK)) / 10) * 10, 2, '0'), ':00') AS base_time,
        CONCAT(DATE_FORMAT(result_group.STAT_TIME, '%Y-%m-%d %H:'), LPAD(FLOOR(MINUTE(result_group.STAT_TIME) / 10) * 10, 2, '0'), ':00') AS past_time,
                result_group.CID as past_cid,
                result_group.SERVER_ID as past_serverId,
                SUM(result_group.SERVER_ID) as past_server_id_total,
                SUM(result_group.SUCC_CNT) as past_succ_cnt_total,
                SUM(result_group.FAIL_CNT) as past_fail_cnt_total,
                SUM(result_group.TR_SUCC_CNT) as past_tr_succ_cnt_total,
                SUM(result_group.TR_FAIL_CNT) as past_tr_fail_cnt_total,
                SUM(result_group.FC_OVER_CNT) as past_fc_over_cnt_total,
                SUM(result_group.INVALID_FORMAT_CNT) as past_invalid_format_cnt_total,
                SUM(result_group.INVALID_DEST_CNT) as past_invalid_dest_cnt_total,
                SUM(result_group.INVALID_CID_CNT)  as past_invalid_cid_cnt_total
    FROM (
                     select CID,COMPANY_GROUP, COMPANY, SERVER_ID, STAT_TIME, CB, SUCC_CNT, FAIL_CNT, TR_SUCC_CNT, TR_FAIL_CNT, FC_OVER_CNT, INVALID_FORMAT_CNT, INVALID_DEST_CNT, INVALID_CID_CNT from
                         (select cbc.CP_CID, cbcg.COMPANY_GROUP, cbcg.COMPANY from CID_BY_COMPANY cbc
                                                  join VVISDB_VM.CID_BY_COMPANY_GROUP cbcg /*ON cbcg.COMPANY_GROUP = :comGroup AND cbcg.COMPANY = :com AND cbcg.SERVER_ID = :serverId*/
                                                                        where cbc.SERVER_ID = cbcg.SERVER_ID AND cbc.COMPANY = cbcg.COMPANY) as cidByCompanyGroups
                                join CID_CB_DAY_STAT dayStatData on STAT_TIME BETWEEN DATE_SUB(:startDate, INTERVAL :pastWeek WEEK) AND DATE_SUB(:endDate, INTERVAL :pastWeek WEEK)
                                where dayStatData.CID in(cidByCompanyGroups.CP_CID)) as result_group
    GROUP BY base_time
) as pastData
ON timeline.dateTime = pastData.base_time
JOIN TotalFcOverCnt
JOIN InvalidFormatCnt
JOIN InvalidCidCnt
JOIN InvalidDestCnt
;

/*국사[전체], 사업자그룹[선택]*/
WITH RECURSIVE TimeRange AS (
    SELECT :startDate AS dateTime
    UNION ALL
    SELECT DATE_ADD(dateTime, INTERVAL 10 MINUTE)
    FROM TimeRange
    WHERE dateTime < :endDate
),
TotalFcOverCnt AS (
    SELECT SUM(FC_OVER_CNT) AS total_fc_over_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
),
InvalidFormatCnt AS (
    SELECT SUM(INVALID_FORMAT_CNT) AS total_invalid_format_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
),
InvalidDestCnt AS (
    SELECT SUM(INVALID_DEST_CNT) AS total_invalid_dest_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
),
InvalidCidCnt AS (
    SELECT SUM(INVALID_CID_CNT) AS total_invalid_cid_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
)
SELECT
    dateTime,
    stat_time_group,
    server_id_total,
    succ_cnt_total,
    fail_cnt_total,
    tr_succ_cnt_total,
    tr_fail_cnt_total,
    fc_over_cnt_total,
    (fc_over_cnt_total / total_fc_over_cnt) * 100 AS fc_over_cnt_percentage,
    invalid_format_cnt_total,
    (invalid_format_cnt_total / total_invalid_format_cnt) * 100 AS invalid_format_cnt_percentage,
    invalid_dest_cnt_total,
    (invalid_dest_cnt_total / total_invalid_dest_cnt) * 100 AS invalid_dest_cnt_percentage,
    invalid_cid_cnt_total,
    (invalid_cid_cnt_total / total_invalid_cid_cnt) * 100 AS invalid_cid_cnt_percentage,
    base_time,
    past_time,
    past_cid,
    past_serverId,
    past_server_id_total,
    past_succ_cnt_total,
    past_fail_cnt_total,
    past_tr_succ_cnt_total,
    past_tr_fail_cnt_total,
    past_fc_over_cnt_total,
    past_invalid_format_cnt_total,
    past_invalid_dest_cnt_total,
    past_invalid_cid_cnt_total
FROM TimeRange AS timeline
LEFT OUTER JOIN (
    SELECT CONCAT(DATE_FORMAT(result_group.STAT_TIME, '%Y-%m-%d %H:'), LPAD(FLOOR(MINUTE(result_group.STAT_TIME) / 10) * 10, 2, '0'), ':00') AS stat_time_group,
#            result_group.CID as cid,
#            result_group.SERVER_ID as serverId,
           SUM(result_group.SERVER_ID) as server_id_total,
           SUM(result_group.SUCC_CNT) as succ_cnt_total,
           SUM(result_group.FAIL_CNT) as fail_cnt_total,
           SUM(result_group.TR_SUCC_CNT) as tr_succ_cnt_total,
           SUM(result_group.TR_FAIL_CNT) as tr_fail_cnt_total,
           SUM(result_group.FC_OVER_CNT) as fc_over_cnt_total,
           SUM(result_group.INVALID_FORMAT_CNT) as invalid_format_cnt_total,
           SUM(result_group.INVALID_DEST_CNT) as invalid_dest_cnt_total,
           SUM(result_group.INVALID_CID_CNT) as invalid_cid_cnt_total
      FROM(
                     select CID,COMPANY_GROUP, COMPANY, SERVER_ID, STAT_TIME, CB, SUCC_CNT, FAIL_CNT, TR_SUCC_CNT, TR_FAIL_CNT, FC_OVER_CNT, INVALID_FORMAT_CNT, INVALID_DEST_CNT, INVALID_CID_CNT from
                         (select cbc.CP_CID, cbcg.COMPANY_GROUP, cbcg.COMPANY from CID_BY_COMPANY cbc
                                                  join VVISDB_VM.CID_BY_COMPANY_GROUP cbcg ON cbcg.COMPANY_GROUP = :comGroup AND cbcg.COMPANY = :com /*AND cbcg.SERVER_ID = :serverId*/
                                                                        where cbc.SERVER_ID = cbcg.SERVER_ID AND cbc.COMPANY = cbcg.COMPANY) as cidByCompanyGroups
                                join CID_CB_DAY_STAT dayStatData on STAT_TIME BETWEEN :startDate AND :endDate
                                where dayStatData.CID in(cidByCompanyGroups.CP_CID)) as result_group
    GROUP BY stat_time_group
) as originData
ON timeline.dateTime = originData.stat_time_group
LEFT OUTER JOIN (
    SELECT
        CONCAT(DATE_FORMAT(DATE_ADD(result_group.STAT_TIME, INTERVAL :pastWeek WEEK), '%Y-%m-%d %H:'), LPAD(FLOOR(MINUTE(DATE_ADD(result_group.STAT_TIME, INTERVAL :pastWeek WEEK)) / 10) * 10, 2, '0'), ':00') AS base_time,
        CONCAT(DATE_FORMAT(result_group.STAT_TIME, '%Y-%m-%d %H:'), LPAD(FLOOR(MINUTE(result_group.STAT_TIME) / 10) * 10, 2, '0'), ':00') AS past_time,
                result_group.CID as past_cid,
                result_group.SERVER_ID as past_serverId,
                SUM(result_group.SERVER_ID) as past_server_id_total,
                SUM(result_group.SUCC_CNT) as past_succ_cnt_total,
                SUM(result_group.FAIL_CNT) as past_fail_cnt_total,
                SUM(result_group.TR_SUCC_CNT) as past_tr_succ_cnt_total,
                SUM(result_group.TR_FAIL_CNT) as past_tr_fail_cnt_total,
                SUM(result_group.FC_OVER_CNT) as past_fc_over_cnt_total,
                SUM(result_group.INVALID_FORMAT_CNT) as past_invalid_format_cnt_total,
                SUM(result_group.INVALID_DEST_CNT) as past_invalid_dest_cnt_total,
                SUM(result_group.INVALID_CID_CNT)  as past_invalid_cid_cnt_total
    FROM (
                     select CID,COMPANY_GROUP, COMPANY, SERVER_ID, STAT_TIME, CB, SUCC_CNT, FAIL_CNT, TR_SUCC_CNT, TR_FAIL_CNT, FC_OVER_CNT, INVALID_FORMAT_CNT, INVALID_DEST_CNT, INVALID_CID_CNT from
                         (select cbc.CP_CID, cbcg.COMPANY_GROUP, cbcg.COMPANY from CID_BY_COMPANY cbc
                                                  join VVISDB_VM.CID_BY_COMPANY_GROUP cbcg ON cbcg.COMPANY_GROUP = :comGroup AND cbcg.COMPANY = :com /*AND cbcg.SERVER_ID = :serverId*/
                                                                        where cbc.SERVER_ID = cbcg.SERVER_ID AND cbc.COMPANY = cbcg.COMPANY) as cidByCompanyGroups
                                join CID_CB_DAY_STAT dayStatData on STAT_TIME BETWEEN DATE_SUB(:startDate, INTERVAL :pastWeek WEEK) AND DATE_SUB(:endDate, INTERVAL :pastWeek WEEK)
                                where dayStatData.CID in(cidByCompanyGroups.CP_CID)) as result_group
    GROUP BY base_time
) as pastData
ON timeline.dateTime = pastData.base_time
JOIN TotalFcOverCnt
JOIN InvalidFormatCnt
JOIN InvalidCidCnt
JOIN InvalidDestCnt
;


/*국사[선택], 사업자그룹[선택]*/
WITH RECURSIVE TimeRange AS (
    SELECT :startDate AS dateTime
    UNION ALL
    SELECT DATE_ADD(dateTime, INTERVAL 10 MINUTE)
    FROM TimeRange
    WHERE dateTime < :endDate
),
TotalFcOverCnt AS (
    SELECT SUM(FC_OVER_CNT) AS total_fc_over_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
),
InvalidFormatCnt AS (
    SELECT SUM(INVALID_FORMAT_CNT) AS total_invalid_format_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
),
InvalidDestCnt AS (
    SELECT SUM(INVALID_DEST_CNT) AS total_invalid_dest_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
),
InvalidCidCnt AS (
    SELECT SUM(INVALID_CID_CNT) AS total_invalid_cid_cnt
    FROM CID_CB_DAY_STAT
    WHERE STAT_TIME BETWEEN :startDate AND :endDate
)
SELECT
    dateTime,
    stat_time_group,
    server_id_total,
    succ_cnt_total,
    fail_cnt_total,
    tr_succ_cnt_total,
    tr_fail_cnt_total,
    fc_over_cnt_total,
    (fc_over_cnt_total / total_fc_over_cnt) * 100 AS fc_over_cnt_percentage,
    invalid_format_cnt_total,
    (invalid_format_cnt_total / total_invalid_format_cnt) * 100 AS invalid_format_cnt_percentage,
    invalid_dest_cnt_total,
    (invalid_dest_cnt_total / total_invalid_dest_cnt) * 100 AS invalid_dest_cnt_percentage,
    invalid_cid_cnt_total,
    (invalid_cid_cnt_total / total_invalid_cid_cnt) * 100 AS invalid_cid_cnt_percentage,
    base_time,
    past_time,
    past_cid,
    past_serverId,
    past_server_id_total,
    past_succ_cnt_total,
    past_fail_cnt_total,
    past_tr_succ_cnt_total,
    past_tr_fail_cnt_total,
    past_fc_over_cnt_total,
    past_invalid_format_cnt_total,
    past_invalid_dest_cnt_total,
    past_invalid_cid_cnt_total
FROM TimeRange AS timeline
LEFT OUTER JOIN (
    SELECT CONCAT(DATE_FORMAT(result_group.STAT_TIME, '%Y-%m-%d %H:'), LPAD(FLOOR(MINUTE(result_group.STAT_TIME) / 10) * 10, 2, '0'), ':00') AS stat_time_group,
#            result_group.CID as cid,
#            result_group.SERVER_ID as serverId,
           SUM(result_group.SERVER_ID) as server_id_total,
           SUM(result_group.SUCC_CNT) as succ_cnt_total,
           SUM(result_group.FAIL_CNT) as fail_cnt_total,
           SUM(result_group.TR_SUCC_CNT) as tr_succ_cnt_total,
           SUM(result_group.TR_FAIL_CNT) as tr_fail_cnt_total,
           SUM(result_group.FC_OVER_CNT) as fc_over_cnt_total,
           SUM(result_group.INVALID_FORMAT_CNT) as invalid_format_cnt_total,
           SUM(result_group.INVALID_DEST_CNT) as invalid_dest_cnt_total,
           SUM(result_group.INVALID_CID_CNT) as invalid_cid_cnt_total
      FROM(
                     select CID,COMPANY_GROUP, COMPANY, SERVER_ID, STAT_TIME, CB, SUCC_CNT, FAIL_CNT, TR_SUCC_CNT, TR_FAIL_CNT, FC_OVER_CNT, INVALID_FORMAT_CNT, INVALID_DEST_CNT, INVALID_CID_CNT from
                         (select cbc.CP_CID, cbcg.COMPANY_GROUP, cbcg.COMPANY from CID_BY_COMPANY cbc
                                                  join VVISDB_VM.CID_BY_COMPANY_GROUP cbcg ON cbcg.COMPANY_GROUP = :comGroup AND cbcg.COMPANY = :com AND cbcg.SERVER_ID = :serverId
                                                                        where cbc.SERVER_ID = cbcg.SERVER_ID AND cbc.COMPANY = cbcg.COMPANY) as cidByCompanyGroups
                                join CID_CB_DAY_STAT dayStatData on STAT_TIME BETWEEN :startDate AND :endDate
                                where dayStatData.CID in(cidByCompanyGroups.CP_CID)) as result_group
    GROUP BY stat_time_group
) as originData
ON timeline.dateTime = originData.stat_time_group
LEFT OUTER JOIN (
    SELECT
        CONCAT(DATE_FORMAT(DATE_ADD(result_group.STAT_TIME, INTERVAL :pastWeek WEEK), '%Y-%m-%d %H:'), LPAD(FLOOR(MINUTE(DATE_ADD(result_group.STAT_TIME, INTERVAL :pastWeek WEEK)) / 10) * 10, 2, '0'), ':00') AS base_time,
        CONCAT(DATE_FORMAT(result_group.STAT_TIME, '%Y-%m-%d %H:'), LPAD(FLOOR(MINUTE(result_group.STAT_TIME) / 10) * 10, 2, '0'), ':00') AS past_time,
                result_group.CID as past_cid,
                result_group.SERVER_ID as past_serverId,
                SUM(result_group.SERVER_ID) as past_server_id_total,
                SUM(result_group.SUCC_CNT) as past_succ_cnt_total,
                SUM(result_group.FAIL_CNT) as past_fail_cnt_total,
                SUM(result_group.TR_SUCC_CNT) as past_tr_succ_cnt_total,
                SUM(result_group.TR_FAIL_CNT) as past_tr_fail_cnt_total,
                SUM(result_group.FC_OVER_CNT) as past_fc_over_cnt_total,
                SUM(result_group.INVALID_FORMAT_CNT) as past_invalid_format_cnt_total,
                SUM(result_group.INVALID_DEST_CNT) as past_invalid_dest_cnt_total,
                SUM(result_group.INVALID_CID_CNT)  as past_invalid_cid_cnt_total
    FROM (
                     select CID,COMPANY_GROUP, COMPANY, SERVER_ID, STAT_TIME, CB, SUCC_CNT, FAIL_CNT, TR_SUCC_CNT, TR_FAIL_CNT, FC_OVER_CNT, INVALID_FORMAT_CNT, INVALID_DEST_CNT, INVALID_CID_CNT from
                         (select cbc.CP_CID, cbcg.COMPANY_GROUP, cbcg.COMPANY from CID_BY_COMPANY cbc
                                                  join VVISDB_VM.CID_BY_COMPANY_GROUP cbcg ON cbcg.COMPANY_GROUP = :comGroup AND cbcg.COMPANY = :com AND cbcg.SERVER_ID = :serverId
                                                                        where cbc.SERVER_ID = cbcg.SERVER_ID AND cbc.COMPANY = cbcg.COMPANY) as cidByCompanyGroups
                                join CID_CB_DAY_STAT dayStatData on STAT_TIME BETWEEN DATE_SUB(:startDate, INTERVAL :pastWeek WEEK) AND DATE_SUB(:endDate, INTERVAL :pastWeek WEEK)
                                where dayStatData.CID in(cidByCompanyGroups.CP_CID)) as result_group
    GROUP BY base_time
) as pastData
ON timeline.dateTime = pastData.base_time
JOIN TotalFcOverCnt
JOIN InvalidFormatCnt
JOIN InvalidCidCnt
JOIN InvalidDestCnt
;


/*국사[선택], 사업자그룹[전체]*/
WITH RECURSIVE
    TimeRange AS (SELECT :startDate AS dateTime
                  UNION ALL
                  SELECT DATE_ADD(dateTime, INTERVAL 10 MINUTE)
                  FROM TimeRange
                  WHERE dateTime < :endDate),
    TotalFcOverCnt AS (SELECT SUM(FC_OVER_CNT) AS total_fc_over_cnt
                       FROM CID_CB_DAY_STAT
                       WHERE STAT_TIME BETWEEN :startDate AND :endDate),
    InvalidFormatCnt AS (SELECT SUM(INVALID_FORMAT_CNT) AS total_invalid_format_cnt
                         FROM CID_CB_DAY_STAT
                         WHERE STAT_TIME BETWEEN :startDate AND :endDate),
    InvalidDestCnt AS (SELECT SUM(INVALID_DEST_CNT) AS total_invalid_dest_cnt
                       FROM CID_CB_DAY_STAT
                       WHERE STAT_TIME BETWEEN :startDate AND :endDate),
    InvalidCidCnt AS (SELECT SUM(INVALID_CID_CNT) AS total_invalid_cid_cnt
                      FROM CID_CB_DAY_STAT
                      WHERE STAT_TIME BETWEEN :startDate AND :endDate)
SELECT dateTime,
       stat_time_group,
       server_id_total,
       succ_cnt_total,
       fail_cnt_total,
       tr_succ_cnt_total,
       tr_fail_cnt_total,
       fc_over_cnt_total,
       (fc_over_cnt_total / total_fc_over_cnt) * 100               AS fc_over_cnt_percentage,
       invalid_format_cnt_total,
       (invalid_format_cnt_total / total_invalid_format_cnt) * 100 AS invalid_format_cnt_percentage,
       invalid_dest_cnt_total,
       (invalid_dest_cnt_total / total_invalid_dest_cnt) * 100     AS invalid_dest_cnt_percentage,
       invalid_cid_cnt_total,
       (invalid_cid_cnt_total / total_invalid_cid_cnt) * 100       AS invalid_cid_cnt_percentage,
       base_time,
       past_time,
       past_cid,
       past_serverId,
       past_server_id_total,
       past_succ_cnt_total,
       past_fail_cnt_total,
       past_tr_succ_cnt_total,
       past_tr_fail_cnt_total,
       past_fc_over_cnt_total,
       past_invalid_format_cnt_total,
       past_invalid_dest_cnt_total,
       past_invalid_cid_cnt_total
FROM TimeRange AS timeline
         LEFT OUTER JOIN (SELECT CONCAT(DATE_FORMAT(DATE_ADD(result_group.STAT_TIME, INTERVAL :pastWeek WEEK),
                                                    '%Y-%m-%d'), ' 00:00:00') AS stat_time_group,
#            result_group.CID as cid,
#            result_group.SERVER_ID as serverId,
                                 SUM(result_group.SERVER_ID)                  as server_id_total,
                                 SUM(result_group.SUCC_CNT)                   as succ_cnt_total,
                                 SUM(result_group.FAIL_CNT)                   as fail_cnt_total,
                                 SUM(result_group.TR_SUCC_CNT)                as tr_succ_cnt_total,
                                 SUM(result_group.TR_FAIL_CNT)                as tr_fail_cnt_total,
                                 SUM(result_group.FC_OVER_CNT)                as fc_over_cnt_total,
                                 SUM(result_group.INVALID_FORMAT_CNT)         as invalid_format_cnt_total,
                                 SUM(result_group.INVALID_DEST_CNT)           as invalid_dest_cnt_total,
                                 SUM(result_group.INVALID_CID_CNT)            as invalid_cid_cnt_total
                          FROM (select CID,
                                       COMPANY_GROUP,
                                       COMPANY,
                                       SERVER_ID,
                                       STAT_TIME,
                                       CB,
                                       SUCC_CNT,
                                       FAIL_CNT,
                                       TR_SUCC_CNT,
                                       TR_FAIL_CNT,
                                       FC_OVER_CNT,
                                       INVALID_FORMAT_CNT,
                                       INVALID_DEST_CNT,
                                       INVALID_CID_CNT
                                from (select cbc.CP_CID, cbcg.COMPANY_GROUP, cbcg.COMPANY
                                      from CID_BY_COMPANY cbc
                                               join VVISDB_VM.CID_BY_COMPANY_GROUP cbcg
                                                    ON /*cbcg.COMPANY_GROUP = :comGroup AND cbcg.COMPANY = :com AND */cbcg.SERVER_ID = :serverId
                                      where cbc.SERVER_ID = cbcg.SERVER_ID
                                        AND cbc.COMPANY = cbcg.COMPANY) as cidByCompanyGroups
                                         join CID_CB_DAY_STAT dayStatData on STAT_TIME BETWEEN :startDate AND :endDate
                                where dayStatData.CID in (cidByCompanyGroups.CP_CID)) as result_group
                          GROUP BY stat_time_group) as originData
                         ON timeline.dateTime = originData.stat_time_group
         LEFT OUTER JOIN (SELECT CONCAT(DATE_FORMAT(DATE_ADD(result_group.STAT_TIME, INTERVAL :pastWeek WEEK),
                                                    '%Y-%m-%d'), LPAD(
                                                FLOOR(MINUTE(DATE_ADD(result_group.STAT_TIME, INTERVAL :pastWeek WEEK)) /
                                                      10) * 10, 2, '0'), ':00') AS base_time,
                                 CONCAT(DATE_FORMAT(DATE_ADD(result_group.STAT_TIME, INTERVAL :pastWeek WEEK),
                                                    '%Y-%m-%d'), ' 00:00:00')   AS past_time,
                                 result_group.CID                               as past_cid,
                                 result_group.SERVER_ID                         as past_serverId,
                                 SUM(result_group.SERVER_ID)                    as past_server_id_total,
                                 SUM(result_group.SUCC_CNT)                     as past_succ_cnt_total,
                                 SUM(result_group.FAIL_CNT)                     as past_fail_cnt_total,
                                 SUM(result_group.TR_SUCC_CNT)                  as past_tr_succ_cnt_total,
                                 SUM(result_group.TR_FAIL_CNT)                  as past_tr_fail_cnt_total,
                                 SUM(result_group.FC_OVER_CNT)                  as past_fc_over_cnt_total,
                                 SUM(result_group.INVALID_FORMAT_CNT)           as past_invalid_format_cnt_total,
                                 SUM(result_group.INVALID_DEST_CNT)             as past_invalid_dest_cnt_total,
                                 SUM(result_group.INVALID_CID_CNT)              as past_invalid_cid_cnt_total
                          FROM (select CID,
                                       COMPANY_GROUP,
                                       COMPANY,
                                       SERVER_ID,
                                       STAT_TIME,
                                       CB,
                                       SUCC_CNT,
                                       FAIL_CNT,
                                       TR_SUCC_CNT,
                                       TR_FAIL_CNT,
                                       FC_OVER_CNT,
                                       INVALID_FORMAT_CNT,
                                       INVALID_DEST_CNT,
                                       INVALID_CID_CNT
                                from (select cbc.CP_CID, cbcg.COMPANY_GROUP, cbcg.COMPANY
                                      from CID_BY_COMPANY cbc
                                               join VVISDB_VM.CID_BY_COMPANY_GROUP cbcg
                                                    ON /*cbcg.COMPANY_GROUP = :comGroup AND cbcg.COMPANY = :com AND */cbcg.SERVER_ID = :serverId
                                      where cbc.SERVER_ID = cbcg.SERVER_ID
                                        AND cbc.COMPANY = cbcg.COMPANY) as cidByCompanyGroups
                                         join CID_CB_DAY_STAT dayStatData
                                              on STAT_TIME BETWEEN DATE_SUB(:startDate, INTERVAL :pastWeek WEEK) AND DATE_SUB(:endDate, INTERVAL :pastWeek WEEK)
                                where dayStatData.CID in (cidByCompanyGroups.CP_CID)) as result_group
                          GROUP BY base_time) as pastData
                         ON timeline.dateTime = pastData.base_time
         JOIN TotalFcOverCnt
         JOIN InvalidFormatCnt
         JOIN InvalidCidCnt
         JOIN InvalidDestCnt;

