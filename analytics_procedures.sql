-- ==============================================================================
-- analytics_procedures.sql
-- Description: Advanced SQL reporting procedures for the Instrument Repair Shop
-- RDBMS: PostgreSQL
-- ==============================================================================

-- Stored Procedure: Generate Monthly Luthier Performance & Revenue Report
CREATE OR REPLACE FUNCTION generate_luthier_performance_report(target_month DATE)
RETURNS TABLE (
    luthier_id INT,
    luthier_name VARCHAR,
    total_repairs INT,
    monthly_revenue DECIMAL(10,2),
    revenue_rank INT,
    mom_growth_percentage DECIMAL(5,2)
) 
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    -- CTE 1: Aggregate current month and previous month data
    WITH MonthlyAggregates AS (
        SELECT 
            l.id AS l_id,
            l.full_name,
            DATE_TRUNC('month', o.completed_at) AS report_month,
            COUNT(o.id) AS repairs_count,
            SUM(o.total_order_value) AS revenue
        FROM luthiers l
        -- Complex JOIN linking luthiers, orders, and logistics data
        LEFT JOIN orders o ON l.id = o.luthier_id
        INNER JOIN logistics_tracking t ON o.id = t.order_id
        WHERE o.status = 'COMPLETED' 
          AND t.delivery_status = 'DELIVERED'
        GROUP BY l.id, l.full_name, DATE_TRUNC('month', o.completed_at)
    ),
    -- CTE 2: Apply Window Functions for Ranking and Month-over-Month (MoM) Growth
    PerformanceMetrics AS (
        SELECT 
            l_id,
            full_name,
            repairs_count,
            revenue,
            -- Window Function 1: Rank luthiers by revenue in the current month
            RANK() OVER (PARTITION BY report_month ORDER BY revenue DESC) AS current_rank,
            
            -- Window Function 2: Fetch the previous month's revenue for the same luthier
            LAG(revenue, 1) OVER (PARTITION BY l_id ORDER BY report_month) AS prev_month_revenue
        FROM MonthlyAggregates
        WHERE report_month = DATE_TRUNC('month', target_month) 
           OR report_month = DATE_TRUNC('month', target_month) - INTERVAL '1 month'
    )
    -- Final SELECT: Calculate final percentages and format output
    SELECT 
        pm.l_id,
        pm.full_name,
        pm.repairs_count::INT,
        pm.revenue::DECIMAL(10,2),
        pm.current_rank::INT,
        -- Calculate Month-over-Month Growth % safely (avoiding division by zero)
        COALESCE(
            ROUND(((pm.revenue - pm.prev_month_revenue) / NULLIF(pm.prev_month_revenue, 0)) * 100, 2), 
            0.00
        )::DECIMAL(5,2) AS growth_pct
    FROM PerformanceMetrics pm
    -- Only output the target month (filtering out the previous month used for the LAG calculation)
    WHERE report_month = DATE_TRUNC('month', target_month)
    ORDER BY pm.current_rank ASC;
END;
$$;

-- Example Execution:
-- SELECT * FROM generate_luthier_performance_report('2024-05-01');