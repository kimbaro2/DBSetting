 WITH RECURSIVE TimeRange AS (
                            SELECT :startDate AS dateTime
                            UNION ALL
                            SELECT DATE_ADD(dateTime, INTERVAL 1 MINUTE)
                            FROM TimeRange
                            WHERE dateTime < :endDate
                        ),
                        TotalFcOverCnt AS (
                            SELECT SUM(FC_OVER_CNT) AS total_fc_over_cnt
                            FROM CID_CB_MIN_STAT
                            WHERE STAT_TIME BETWEEN :startDate AND :endDate
                        ),
                        InvalidFormatCnt AS (
                            SELECT SUM(INVALID_FORMAT_CNT) AS total_invalid_format_cnt
                            FROM CID_CB_MIN_STAT
                            WHERE STAT_TIME BETWEEN :startDate AND :endDate
                        ),
                        InvalidDestCnt AS (
                            SELECT SUM(INVALID_DEST_CNT) AS total_invalid_dest_cnt
                            FROM CID_CB_MIN_STAT
                            WHERE STAT_TIME BETWEEN :startDate AND :endDate
                        ),
                        InvalidCidCnt AS (
                            SELECT SUM(INVALID_CID_CNT) AS total_invalid_cid_cnt
                            FROM CID_CB_MIN_STAT
                            WHERE STAT_TIME BETWEEN :startDate AND :endDate
                        )
                        SELECT
                            timeline.dateTime,
                            originData.stat_time_group,
                            originData.cid,
                            originData.serverId,
                            originData.server_id_total,
                            originData.succ_cnt_total,
                            originData.fail_cnt_total,
                            originData.tr_succ_cnt_total,
                            originData.tr_fail_cnt_total,
                            originData.fc_over_cnt_total,
                            (originData.fc_over_cnt_total / total_fc_over_cnt) * 100 AS fc_over_cnt_percentage,
                            originData.invalid_format_cnt_total,
                            (originData.invalid_format_cnt_total / total_invalid_format_cnt) * 100 AS invalid_format_cnt_percentage,
                            originData.invalid_dest_cnt_total,
                            (originData.invalid_dest_cnt_total / total_invalid_dest_cnt) * 100 AS invalid_dest_cnt_percentage,
                            originData.invalid_cid_cnt_total,
                            (originData.invalid_cid_cnt_total / total_invalid_cid_cnt) * 100 AS invalid_cid_cnt_percentage,
                            pastData.base_time,
                            pastData.past_time,
                            pastData.past_cid,
                            pastData.past_serverId,
                            pastData.past_server_id_total,
                            pastData.past_succ_cnt_total,
                            pastData.past_fail_cnt_total,
                            pastData.past_tr_succ_cnt_total,
                            pastData.past_tr_fail_cnt_total,
                            pastData.past_fc_over_cnt_total,
                            pastData.past_invalid_format_cnt_total,
                            pastData.past_invalid_dest_cnt_total,
                            pastData.past_invalid_cid_cnt_total
                        FROM TimeRange AS timeline
                        LEFT JOIN (
                            SELECT
                                CONCAT(DATE_FORMAT(result_group.STAT_TIME, '%Y-%m-%d %H:%i'), ':00') AS stat_time_group,
                                result_group.CID AS cid,
                                result_group.SERVER_ID AS serverId,
                                SUM(result_group.SERVER_ID) AS server_id_total,
                                SUM(result_group.SUCC_CNT) AS succ_cnt_total,
                                SUM(result_group.FAIL_CNT) AS fail_cnt_total,
                                SUM(result_group.TR_SUCC_CNT) AS tr_succ_cnt_total,
                                SUM(result_group.TR_FAIL_CNT) AS tr_fail_cnt_total,
                                SUM(result_group.FC_OVER_CNT) AS fc_over_cnt_total,
                                SUM(result_group.INVALID_FORMAT_CNT) AS invalid_format_cnt_total,
                                SUM(result_group.INVALID_DEST_CNT) AS invalid_dest_cnt_total,
                                SUM(result_group.INVALID_CID_CNT) AS invalid_cid_cnt_total
                            FROM CID_CB_MIN_STAT result_group
                            WHERE result_group.STAT_TIME BETWEEN :startDate AND :endDate
                            AND result_group.CID = :cid
                            AND result_group.SERVER_ID = :serverId
                            GROUP BY stat_time_group, result_group.CID, result_group.SERVER_ID
                        ) AS originData ON timeline.dateTime = originData.stat_time_group
                        LEFT JOIN (
                            SELECT
                                CONCAT(DATE_FORMAT(DATE_ADD(result_group.STAT_TIME, INTERVAL :pastWeek WEEK), '%Y-%m-%d %H:%i'), ':00') AS base_time,
                                CONCAT(DATE_FORMAT(result_group.STAT_TIME, '%Y-%m-%d %H:%i'), ':00') AS past_time,
                                result_group.CID AS past_cid,
                                result_group.SERVER_ID AS past_serverId,
                                SUM(result_group.SERVER_ID) AS past_server_id_total,
                                SUM(result_group.SUCC_CNT) AS past_succ_cnt_total,
                                SUM(result_group.FAIL_CNT) AS past_fail_cnt_total,
                                SUM(result_group.TR_SUCC_CNT) AS past_tr_succ_cnt_total,
                                SUM(result_group.TR_FAIL_CNT) AS past_tr_fail_cnt_total,
                                SUM(result_group.FC_OVER_CNT) AS past_fc_over_cnt_total,
                                SUM(result_group.INVALID_FORMAT_CNT) AS past_invalid_format_cnt_total,
                                SUM(result_group.INVALID_DEST_CNT) AS past_invalid_dest_cnt_total,
                                SUM(result_group.INVALID_CID_CNT) AS past_invalid_cid_cnt_total
                            FROM CID_CB_MIN_STAT result_group
                            WHERE result_group.STAT_TIME BETWEEN DATE_SUB(:startDate, INTERVAL :pastWeek WEEK) AND DATE_SUB(:endDate, INTERVAL :pastWeek WEEK)
                            AND result_group.CID = :cid
                            AND result_group.SERVER_ID = :serverId
                            GROUP BY base_time, result_group.CID, result_group.SERVER_ID
                        ) AS pastData ON timeline.dateTime = pastData.base_time
                        JOIN TotalFcOverCnt
                        JOIN InvalidFormatCnt
                        JOIN InvalidCidCnt
                        JOIN InvalidDestCnt;