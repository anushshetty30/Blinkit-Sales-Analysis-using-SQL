/*---------------------------Creating DB----------------------------------------------------*/

create database if not exists Blinkit_Sales

use Blinkit_Sales

----------------------------------------------------------------------------------------------

/*------------------------------------Table- Blinkit------------------------------------*/

create table blinkit (
	Item_Identifier varchar(10),
	Item_Weight decimal(10,4),
    Item_Fat_Content varchar(10),
    Item_Visibility decimal(12,10),
    Item_Type varchar(50),
    Item_MRP decimal(10,4),
    Outlet_Identifier varchar(10),
    Outlet_Establishment_Year year,
    Outlet_Size varchar(10),
    Outlet_Location_Type enum('Tier 1', 'Tier 2', 'Tier 3'),
    Outlet_Type varchar(50),
    Item_Outlet_Sales decimal(12,4)
)

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Blinkit Sales Analysis.csv'
INTO TABLE blinkit
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

------------------------------------------------------------------------------------------------------------
