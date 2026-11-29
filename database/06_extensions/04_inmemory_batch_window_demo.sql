-- Kịch bản mô phỏng thuật toán gom mẻ tráng phim (Batching) bằng CTE & Window Functions.
-- Toàn bộ chạy trên biến bảng @MockQueue trong RAM phiên làm việc, chạy xong tự giải phóng,
-- không đọc hay ghi bất kỳ bảng nào trong CSDL.

SET NOCOUNT ON;

DECLARE @TankCapacity INT = 10;

DECLARE @MockQueue TABLE (
    ticket_no    INT          NOT NULL PRIMARY KEY,
    process_type VARCHAR(15)  NOT NULL,
    film_name    NVARCHAR(80) NOT NULL,
    roll_count   INT          NOT NULL,
    received_at  DATETIME2(0) NOT NULL
);

INSERT INTO @MockQueue (ticket_no, process_type, film_name, roll_count, received_at)
VALUES
    (101, 'C-41',  N'Kodak ColorPlus 200',    3, '2026-11-25 08:15:00'),
    (102, 'C-41',  N'Fujifilm C200',          4, '2026-11-25 08:40:00'),
    (103, 'C-41',  N'Kodak Portra 400',       5, '2026-11-25 09:05:00'),
    (104, 'ECN-2', N'Kodak Vision3 500T',     4, '2026-11-25 09:10:00'),
    (105, 'ECN-2', N'Kodak Vision3 250D',     3, '2026-11-25 09:30:00'),
    (106, 'B&W',   N'Ilford HP5 Plus 400',    2, '2026-11-25 09:45:00');

WITH RunningTotals AS (
    SELECT
        ticket_no,
        process_type,
        film_name,
        roll_count,
        received_at,
        SUM(roll_count) OVER (
            PARTITION BY process_type
            ORDER BY received_at ASC, ticket_no ASC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_rolls
    FROM @MockQueue
)
SELECT
    ticket_no,
    process_type,
    film_name,
    roll_count,
    cumulative_rolls,
    ((cumulative_rolls - 1) / @TankCapacity) + 1 AS assigned_tank_batch_no
FROM RunningTotals
ORDER BY process_type ASC, assigned_tank_batch_no ASC, ticket_no ASC;
GO
