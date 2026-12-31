-- ===========================================================================================================================
-- 1. Find Duplicate Records
-- ===========================================================================================================================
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



