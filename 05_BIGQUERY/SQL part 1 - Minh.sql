--------------------------------------

SELECT *
FROM `RollingSalesNY.Bronx`;

--------------------------------------

SELECT `LAND SQUARE FEET`
FROM `RollingSalesNY.Bronx`;

--------------------------------------

CREATE OR REPLACE TABLE `RollingSalesNY.all_boroughs_data` AS
SELECT *, 'Manhattan' AS CITY FROM `RollingSalesNY.Manhattan`
UNION ALL
SELECT *, 'Brooklyn' AS CITY FROM `RollingSalesNY.Brooklyn`
UNION ALL
SELECT *, 'Queens' AS CITY FROM `RollingSalesNY.Queens`
UNION ALL
SELECT *, 'Bronx' AS CITY FROM `RollingSalesNY.Bronx`
UNION ALL
SELECT *, 'Statenisland' AS CITY FROM `RollingSalesNY.Statenisland`;

-------------------------------------

CREATE OR REPLACE TABLE `RollingSalesNY.cleaned_table` AS SELECT BOROUGH, 
  NEIGHBORHOOD, 
  `BUILDING CLASS CATEGORY` AS BUILDING_CLASS_CATEGORY, 
  `TAX CLASS AT PRESENT` AS TAX_CLASS_AT_PRESENT,
  BLOCK, 
  LOT, 
  EASEMENT, 
  `BUILDING CLASS AT PRESENT` AS BUILDING_CLASS_AT_PRESENT, 
  ADDRESS, 
  `APARTMENT NUMBER` AS APARTMENT_NUMBER, 
  `ZIP CODE` AS ZIP_CODE, 
  `RESIDENTIAL UNITS` AS RESIDENTIAL_UNITS,
  `COMMERCIAL UNITS` AS COMMERCIAL_UNITS, 
  `TOTAL UNITS` AS TOTAL_UNITS, 
  `LAND SQUARE FEET` AS LAND_SQUARE_FEET, 
  `GROSS SQUARE FEET` AS GROSS_SQUARE_FEET, 
  `YEAR BUILT` AS YEAR_BUILT, 
  `TAX CLASS AT TIME OF SALE` AS TAX_CLASS_AT_TIME_OF_SALE, 
  `BUILDING CLASS AT TIME OF SALE` AS BUILDING_CLASS_AT_TIME_OF_SALE, 
  ` SALE PRICE ` AS SALE_PRICE, 
  `SALE DATE` AS SALE_DATE, 
  CITY
FROM `RollingSalesNY.all_boroughs_data`;

-----------------------------------

SELECT BOROUGH, LAND_SQUARE_FEET, SALE_PRICE, CITY
FROM `RollingSalesNY.cleaned_table`
