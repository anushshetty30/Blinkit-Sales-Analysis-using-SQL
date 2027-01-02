-- ===========================================================================================================================
-- 1. Find Duplicate Records
-- The table does not have a defined Primary Key.
-- Item_Identifier and Outlet_Identifier together identify a unique product at a specific outlet (composite business key).
-- Therefore, these two columns are used to check for duplicate product-outlet records.
-- ===========================================================================================================================

SELECT Item_Identifier, Outlet_Identifier, COUNT(*) AS cnt
FROM blinkit
GROUP BY Item_Identifier, Outlet_Identifier
HAVING COUNT(*) > 1;

-- ===========================================================================================================================
-- Check for exact duplicate rows
-- This tells you whether completely identical records exist.
-- So for a row to appear, all 12 column values must be exactly the same in another row.
-- ===========================================================================================================================

SELECT Item_Identifier, Item_Weight, Item_Fat_Content, Item_Visibility, Item_Type, Item_MRP, Outlet_Identifier, Outlet_Establishment_Year, Outlet_Identifier, 
Outlet_Size, Outlet_Location_Type, Outlet_Type, Item_Outlet_Sales, 
COUNT(*) AS cnt
FROM blinkit
GROUP BY Item_Identifier, Item_Weight, Item_Fat_Content, Item_Visibility, Item_Type, Item_MRP, Outlet_Identifier, Outlet_Establishment_Year, Outlet_Identifier, 
Outlet_Size, Outlet_Location_Type, Outlet_Type, Item_Outlet_Sales
HAVING COUNT(*) > 1;

-- ===========================================================================================================================
-- 2. Handle Missing Values - Identify NULL Values
-- Check the NULL count for each column to identify missing data that requires cleaning or appropriate handling.
-- ===========================================================================================================================

SELECT 'Item_Identifier' AS columns, COUNT(*) AS NullCount
FROM blinkit
WHERE Item_Identifier IS NULL

UNION ALL

SELECT 'Item_Weight', COUNT(*)
FROM blinkit
WHERE Item_Weight IS NULL

UNION ALL

SELECT 'Item_Fat_Content', COUNT(*)
FROM blinkit
WHERE Item_Fat_Content IS NULL

UNION ALL

SELECT 'Item_Visibility', COUNT(*)
FROM blinkit
WHERE Item_Visibility IS NULL

UNION ALL

SELECT 'Item_Type', COUNT(*)
FROM blinkit
WHERE Item_Type IS NULL

UNION ALL

SELECT 'Item_MRP', COUNT(*)
FROM blinkit
WHERE Item_MRP IS NULL

UNION ALL

SELECT 'Outlet_Identifier', COUNT(*)
FROM blinkit
WHERE Outlet_Identifier IS NULL

UNION ALL

SELECT 'Outlet_Establishment_Year', COUNT(*)
FROM blinkit
WHERE Outlet_Establishment_Year IS NULL

UNION ALL

SELECT 'Outlet_Size', COUNT(*)
FROM blinkit
WHERE Outlet_Size IS NULL

UNION ALL

SELECT 'Outlet_Location_Type', COUNT(*)
FROM blinkit
WHERE Outlet_Location_Type IS NULL

UNION ALL

SELECT 'Outlet_Type', COUNT(*)
FROM blinkit
WHERE Outlet_Type IS NULL

UNION ALL

SELECT 'Item_Outlet_Sales', COUNT(*)
FROM blinkit
WHERE Item_Outlet_Sales IS NULL;

-- ===========================================================================================================================
-- Alternative Approach
-- NULL values can also be identified using this alternative query approach.
-- ===========================================================================================================================

SELECT
    SUM(CASE WHEN Item_Identifier IS NULL THEN 1 ELSE 0 END) AS Item_Identifier_Null,
    SUM(CASE WHEN Item_Weight IS NULL THEN 1 ELSE 0 END) AS Item_Weight_Null,
    SUM(CASE WHEN Item_Fat_Content IS NULL THEN 1 ELSE 0 END) AS Item_Fat_Content_Null,
    SUM(CASE WHEN Item_Visibility IS NULL THEN 1 ELSE 0 END) AS Item_Visibility_Null,
    SUM(CASE WHEN Item_Type IS NULL THEN 1 ELSE 0 END) AS Item_Type_Null,
    SUM(CASE WHEN Item_MRP IS NULL THEN 1 ELSE 0 END) AS Item_MRP_Null,
    SUM(CASE WHEN Outlet_Identifier IS NULL THEN 1 ELSE 0 END) AS Outlet_Identifier_Null,
    SUM(CASE WHEN Outlet_Establishment_Year IS NULL THEN 1 ELSE 0 END) AS Outlet_Establishment_Year_Null,
    SUM(CASE WHEN Outlet_Size IS NULL THEN 1 ELSE 0 END) AS Outlet_Size_Null,
    SUM(CASE WHEN Outlet_Location_Type IS NULL THEN 1 ELSE 0 END) AS Outlet_Location_Type_Null,
    SUM(CASE WHEN Outlet_Type IS NULL THEN 1 ELSE 0 END) AS Outlet_Type_Null,
    SUM(CASE WHEN Item_Outlet_Sales IS NULL THEN 1 ELSE 0 END) AS Item_Outlet_Sales_Null
FROM blinkit;

-- ===========================================================================================================================
-- Data Cleaning and Data Transformation for Item_Weight
-- For Item_Weight, you should not simply replace NULLs with 0. Weight is a numerical continuous variable.
-- There is an important point here: Item_Identifier identifies the product. If the same product appears in multiple outlets, its weight should generally be the same.
-- We can first try to fill missing weights using the same item's known weight.
-- ===========================================================================================================================

-- Check whether the same Item_Identifier has a known weight
SELECT
    Item_Identifier,
    COUNT(Item_Weight) AS known_weights
FROM blinkit
GROUP BY Item_Identifier
HAVING COUNT(Item_Weight) > 0;

-- Fill missing Item_Weight using the known weight of the same Item_Identifier
UPDATE blinkit b
JOIN (
    SELECT
        Item_Identifier,
        MAX(Item_Weight) AS Item_Weight
    FROM blinkit
    WHERE Item_Weight IS NOT NULL
    GROUP BY Item_Identifier
) x
ON b.Item_Identifier = x.Item_Identifier
SET b.Item_Weight = x.Item_Weight
WHERE b.Item_Weight IS NULL;

-- Alternative Query
UPDATE blinkit b
SET Item_Weight = (
    SELECT MAX(Item_Weight)
    FROM blinkit b2
    WHERE b2.Item_Identifier = b.Item_Identifier
      AND b2.Item_Weight IS NOT NULL
)
WHERE b.Item_Weight IS NULL;

-- Check remaining NULL values
SELECT COUNT(*) AS remaining_nulls
FROM blinkit
WHERE Item_Weight IS NULL;

-- We still have NULLs because an entire Item_Identifier has no known weight, so we will use Median imputation for those remaining records.
