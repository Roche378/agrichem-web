-- AgriChem database for MySQL / MariaDB (from your uploaded schema and data)
CREATE DATABASE IF NOT EXISTS agrichem CHARACTER SET utf8mb4;
USE agrichem;

-- Tables: Suppliers, Customers, Job, Employees, Products, Orders, Order Details
DROP TABLE IF EXISTS `Order Details`;
DROP TABLE IF EXISTS `Orders`;
DROP TABLE IF EXISTS `Products`;
DROP TABLE IF EXISTS `Employees`;
DROP TABLE IF EXISTS `Job`;
DROP TABLE IF EXISTS `Customers`;
DROP TABLE IF EXISTS `Suppliers`;
CREATE TABLE `Suppliers` (
  `Supplier ID` VARCHAR(255) NOT NULL,
  `Supplier Name` VARCHAR(255),
  `Contact Person` VARCHAR(255),
  `Phone Number` VARCHAR(10),
  `Location` VARCHAR(255),
  PRIMARY KEY (`Supplier ID`)
);
CREATE TABLE `Customers` (
  `Customer ID` VARCHAR(255) NOT NULL,
  `Customer Name` VARCHAR(50),
  `Phone Number` VARCHAR(10),
  `Location` VARCHAR(30),
  `Customer Type` VARCHAR(14),
  PRIMARY KEY (`Customer ID`)
);
CREATE TABLE `Job` (
  `Job Category` VARCHAR(255) NOT NULL,
  `Job Description` VARCHAR(255),
  PRIMARY KEY (`Job Category`)
);
CREATE TABLE `Employees` (
  `Employee ID` VARCHAR(255) NOT NULL,
  `Full Name` VARCHAR(255),
  `Position` VARCHAR(255),
  `Phone Number` VARCHAR(10),
  `Date Employed` DATE,
  `Job Category` VARCHAR(255),
  `Year Of Birth` VARCHAR(255),
  PRIMARY KEY (`Employee ID`),
  CONSTRAINT fk_Employees_Job_Category FOREIGN KEY (`Job Category`) REFERENCES `Job` (`Job Category`) ON UPDATE CASCADE ON DELETE RESTRICT
);
CREATE TABLE `Products` (
  `Product ID` VARCHAR(255) NOT NULL,
  `Product Name` VARCHAR(255),
  `Category` VARCHAR(255),
  `Unit Of Measure` VARCHAR(255),
  `Unit Price` DECIMAL(12,2),
  `QUantity In Stock` INT,
  `Supplier ID` VARCHAR(255),
  PRIMARY KEY (`Product ID`),
  CONSTRAINT fk_Products_Supplier_ID FOREIGN KEY (`Supplier ID`) REFERENCES `Suppliers` (`Supplier ID`) ON UPDATE CASCADE ON DELETE CASCADE
);
CREATE TABLE `Orders` (
  `Order ID` VARCHAR(255) NOT NULL,
  `Customer ID` VARCHAR(255),
  `Employee ID` VARCHAR(255),
  `Order Date` DATE,
  `Delivery Status` VARCHAR(255),
  PRIMARY KEY (`Order ID`),
  CONSTRAINT fk_Orders_Customer_ID FOREIGN KEY (`Customer ID`) REFERENCES `Customers` (`Customer ID`) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_Orders_Employee_ID FOREIGN KEY (`Employee ID`) REFERENCES `Employees` (`Employee ID`) ON UPDATE CASCADE ON DELETE CASCADE
);
CREATE TABLE `Order Details` (
  `Order Detail ID` VARCHAR(255) NOT NULL,
  `Order ID` VARCHAR(255),
  `Product ID` VARCHAR(255),
  `Quantity Ordered` SMALLINT,
  `Unit Price At Order` DECIMAL(12,2),
  PRIMARY KEY (`Order Detail ID`),
  CONSTRAINT fk_Order_Details_Order_ID FOREIGN KEY (`Order ID`) REFERENCES `Orders` (`Order ID`) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_Order_Details_Product_ID FOREIGN KEY (`Product ID`) REFERENCES `Products` (`Product ID`) ON UPDATE CASCADE ON DELETE CASCADE
);
-- Suppliers: 10 rows
INSERT INTO `Suppliers` (`Supplier ID`, `Supplier Name`, `Contact Person`, `Phone Number`, `Location`) VALUES ('S001', 'Magala Agrovet', 'James Ambani', '0722123443', 'Homa Bay');
INSERT INTO `Suppliers` (`Supplier ID`, `Supplier Name`, `Contact Person`, `Phone Number`, `Location`) VALUES ('S002', 'Kingdom Agrovet', 'Collins Ferdinant', '0734256780', 'Kiambu');
INSERT INTO `Suppliers` (`Supplier ID`, `Supplier Name`, `Contact Person`, `Phone Number`, `Location`) VALUES ('S003', 'Kentas Farmers Hub', 'Paul Githinji', '0712458794', 'Uasin Gishu');
INSERT INTO `Suppliers` (`Supplier ID`, `Supplier Name`, `Contact Person`, `Phone Number`, `Location`) VALUES ('S004', 'Green Dairy Cooperative', 'Ali Mohad', '0735735589', 'Kilifi');
INSERT INTO `Suppliers` (`Supplier ID`, `Supplier Name`, `Contact Person`, `Phone Number`, `Location`) VALUES ('S005', 'Mama Nyambu Vegetables', 'Mary Neri', '0776456213', 'Nyeri');
INSERT INTO `Suppliers` (`Supplier ID`, `Supplier Name`, `Contact Person`, `Phone Number`, `Location`) VALUES ('S006', 'Kiptoo Farm Venture', 'Nick Kiptoo', '0765432176', 'Eldoret');
INSERT INTO `Suppliers` (`Supplier ID`, `Supplier Name`, `Contact Person`, `Phone Number`, `Location`) VALUES ('S007', 'Kavirondo Farm hub', 'Mosses Noel', '0734215490', 'Migori');
INSERT INTO `Suppliers` (`Supplier ID`, `Supplier Name`, `Contact Person`, `Phone Number`, `Location`) VALUES ('S008', 'Marowa Agrovet', 'Vivian White', '0758632491', 'Siaya');
INSERT INTO `Suppliers` (`Supplier ID`, `Supplier Name`, `Contact Person`, `Phone Number`, `Location`) VALUES ('S009', 'Uwen Farm Produce', 'Wayne Jerry', '0712036976', 'Kericho');
INSERT INTO `Suppliers` (`Supplier ID`, `Supplier Name`, `Contact Person`, `Phone Number`, `Location`) VALUES ('S010', 'Wamgombero Farmers Union', 'Wafula  Vin', '0785963214', 'Vihiga');
-- Customers: 11 rows
INSERT INTO `Customers` (`Customer ID`, `Customer Name`, `Phone Number`, `Location`, `Customer Type`) VALUES ('C7896', 'Kwalima Mark', '0734567890', 'Kisumu', 'Individual');
INSERT INTO `Customers` (`Customer ID`, `Customer Name`, `Phone Number`, `Location`, `Customer Type`) VALUES ('C8490', 'Micah Lokoyoto', '0712345678', 'Nairobi CBD', 'Retailer');
INSERT INTO `Customers` (`Customer ID`, `Customer Name`, `Phone Number`, `Location`, `Customer Type`) VALUES ('C8184', 'Emily Mawasi', '0705987126', 'Kisii', 'Retailer');
INSERT INTO `Customers` (`Customer ID`, `Customer Name`, `Phone Number`, `Location`, `Customer Type`) VALUES ('C8047', 'Edward Omogeni', '0795812342', 'Makueni', 'Individual');
INSERT INTO `Customers` (`Customer ID`, `Customer Name`, `Phone Number`, `Location`, `Customer Type`) VALUES ('C7892', 'Morgan Lema', '0124526780', 'Bomet', 'Wholesaler');
INSERT INTO `Customers` (`Customer ID`, `Customer Name`, `Phone Number`, `Location`, `Customer Type`) VALUES ('C8082', 'Mohamed Ayan', '0723456789', 'Eldoret', 'Wholesaler');
INSERT INTO `Customers` (`Customer ID`, `Customer Name`, `Phone Number`, `Location`, `Customer Type`) VALUES ('C7984', 'Mary Kinoti', '0704199438', 'Kajiado', 'Individual');
INSERT INTO `Customers` (`Customer ID`, `Customer Name`, `Phone Number`, `Location`, `Customer Type`) VALUES ('C7460', 'Erica Kamburi', '0116007441', 'Lodwar', 'Retailer');
INSERT INTO `Customers` (`Customer ID`, `Customer Name`, `Phone Number`, `Location`, `Customer Type`) VALUES ('C7800', 'Axlam  Khan', '0751092102', 'Mombasa', 'Wholesaler');
INSERT INTO `Customers` (`Customer ID`, `Customer Name`, `Phone Number`, `Location`, `Customer Type`) VALUES ('C8092', 'Esther Peresian', '0789743154', 'Homabay', 'Wholesaler');
INSERT INTO `Customers` (`Customer ID`, `Customer Name`, `Phone Number`, `Location`, `Customer Type`) VALUES ('C8083', 'Martin Mkanjala', '0745679023', 'Kiambu', 'Retailer');
-- Job: 4 rows
INSERT INTO `Job` (`Job Category`, `Job Description`) VALUES ('GK1', 'Casual');
INSERT INTO `Job` (`Job Category`, `Job Description`) VALUES ('GK2', 'Temporary');
INSERT INTO `Job` (`Job Category`, `Job Description`) VALUES ('GK3', 'Contract');
INSERT INTO `Job` (`Job Category`, `Job Description`) VALUES ('GK4', 'Permanent');
-- Employees: 13 rows
INSERT INTO `Employees` (`Employee ID`, `Full Name`, `Position`, `Phone Number`, `Date Employed`, `Job Category`, `Year Of Birth`) VALUES ('ED3044', 'Zablon Mutiso', 'Sales Agent', '0723651473', '2024-06-13', 'GK1', '2000');
INSERT INTO `Employees` (`Employee ID`, `Full Name`, `Position`, `Phone Number`, `Date Employed`, `Job Category`, `Year Of Birth`) VALUES ('ED3032', 'Pauline Chepleting', 'Store Clerk', '0156873214', '2026-09-04', 'GK2', '1989');
INSERT INTO `Employees` (`Employee ID`, `Full Name`, `Position`, `Phone Number`, `Date Employed`, `Job Category`, `Year Of Birth`) VALUES ('ED3037', 'Naomi Nafula', 'Manager', '0714752639', '2023-08-23', 'GK3', '1990');
INSERT INTO `Employees` (`Employee ID`, `Full Name`, `Position`, `Phone Number`, `Date Employed`, `Job Category`, `Year Of Birth`) VALUES ('ED3040', 'Jamleck Kiongo', 'ICT Assistant', '0728936541', '2025-12-05', 'GK4', '1980');
INSERT INTO `Employees` (`Employee ID`, `Full Name`, `Position`, `Phone Number`, `Date Employed`, `Job Category`, `Year Of Birth`) VALUES ('ED3090', 'Victor Onyango', 'Accountant', '0746132581', '2024-11-14', 'GK2', '1991');
INSERT INTO `Employees` (`Employee ID`, `Full Name`, `Position`, `Phone Number`, `Date Employed`, `Job Category`, `Year Of Birth`) VALUES ('ED2019', 'Faith Wanjiru', 'Agronomist', '0789562321', '2025-12-05', 'GK1', '1998');
INSERT INTO `Employees` (`Employee ID`, `Full Name`, `Position`, `Phone Number`, `Date Employed`, `Job Category`, `Year Of Birth`) VALUES ('ED2022', 'Daniel Mutua', 'Driver', '0112369874', '2023-08-21', 'GK3', '1976');
INSERT INTO `Employees` (`Employee ID`, `Full Name`, `Position`, `Phone Number`, `Date Employed`, `Job Category`, `Year Of Birth`) VALUES ('ED2038', 'Caroline Kandai', 'Cashier', '0708327486', '2026-08-17', 'GK4', '1996');
INSERT INTO `Employees` (`Employee ID`, `Full Name`, `Position`, `Phone Number`, `Date Employed`, `Job Category`, `Year Of Birth`) VALUES ('ED3059', 'Zachary Esakon', 'Customer Care', '0136952471', '2024-07-20', 'GK2', '1983');
INSERT INTO `Employees` (`Employee ID`, `Full Name`, `Position`, `Phone Number`, `Date Employed`, `Job Category`, `Year Of Birth`) VALUES ('ED3070', 'Susan Chemutai', 'Field Officer', '0726314987', '2026-01-30', 'GK3', '1986');
INSERT INTO `Employees` (`Employee ID`, `Full Name`, `Position`, `Phone Number`, `Date Employed`, `Job Category`, `Year Of Birth`) VALUES ('ED3025', 'Jilo Buya', 'Regional Director', '0725695548', '2024-06-29', 'GK1', '1973');
INSERT INTO `Employees` (`Employee ID`, `Full Name`, `Position`, `Phone Number`, `Date Employed`, `Job Category`, `Year Of Birth`) VALUES ('ED3055', ' Sospeter Kamau', 'Extension Officer', '0704653147', '2024-08-26', 'GK4', '1995');
INSERT INTO `Employees` (`Employee ID`, `Full Name`, `Position`, `Phone Number`, `Date Employed`, `Job Category`, `Year Of Birth`) VALUES ('ED3067', 'Kikorir Gabriel', 'Offloader', '0111321956', '2025-05-18', 'GK3', '1979');
-- Products: 22 rows
INSERT INTO `Products` (`Product ID`, `Product Name`, `Category`, `Unit Of Measure`, `Unit Price`, `QUantity In Stock`, `Supplier ID`) VALUES ('P111', 'Aligator 500 SC', 'pesticide', '250 ml', 350.00, 40, 'S001');
INSERT INTO `Products` (`Product ID`, `Product Name`, `Category`, `Unit Of Measure`, `Unit Price`, `QUantity In Stock`, `Supplier ID`) VALUES ('P112', 'Stricker 3.6% AS', 'Fungicide', '100ml', 600.00, 78, 'S002');
INSERT INTO `Products` (`Product ID`, `Product Name`, `Category`, `Unit Of Measure`, `Unit Price`, `QUantity In Stock`, `Supplier ID`) VALUES ('P113', 'Alphaguard 10EC', 'Insectcide', '500ml', 115.00, 900, 'S001');
INSERT INTO `Products` (`Product ID`, `Product Name`, `Category`, `Unit Of Measure`, `Unit Price`, `QUantity In Stock`, `Supplier ID`) VALUES ('P114', 'Drytouch 250 OD', 'Herbicide', '5 Litres', 27647.00, 25, 'S002');
INSERT INTO `Products` (`Product ID`, `Product Name`, `Category`, `Unit Of Measure`, `Unit Price`, `QUantity In Stock`, `Supplier ID`) VALUES ('P115', 'Lancer', 'Fungal', '90ml', 860.00, 89, 'S003');
INSERT INTO `Products` (`Product ID`, `Product Name`, `Category`, `Unit Of Measure`, `Unit Price`, `QUantity In Stock`, `Supplier ID`) VALUES ('P116', 'Tucker', 'Systematic', '1 Kg', 3100.00, 32, 'S004');
INSERT INTO `Products` (`Product ID`, `Product Name`, `Category`, `Unit Of Measure`, `Unit Price`, `QUantity In Stock`, `Supplier ID`) VALUES ('P117', 'Glypro 480 SL', 'Herbicide', '2Litres', 9059.00, 546, 'S005');
INSERT INTO `Products` (`Product ID`, `Product Name`, `Category`, `Unit Of Measure`, `Unit Price`, `QUantity In Stock`, `Supplier ID`) VALUES ('P118', 'Dizon 60EC', 'Insectcide', '10ml', 200.00, 891, 'S006');
INSERT INTO `Products` (`Product ID`, `Product Name`, `Category`, `Unit Of Measure`, `Unit Price`, `QUantity In Stock`, `Supplier ID`) VALUES ('P119', 'Cropmine 720 SL', 'Herbicide', '1.25 Litres', 8943.00, 58, 'S007');
INSERT INTO `Products` (`Product ID`, `Product Name`, `Category`, `Unit Of Measure`, `Unit Price`, `QUantity In Stock`, `Supplier ID`) VALUES ('P120', 'Agrigrow Highmax 30 C', 'Stimulant', '125ml', 581.00, 216, 'S008');
INSERT INTO `Products` (`Product ID`, `Product Name`, `Category`, `Unit Of Measure`, `Unit Price`, `QUantity In Stock`, `Supplier ID`) VALUES ('P121', 'Duduclear 240 SC', 'Insecticide', '50ml', 456.00, 874, 'S009');
INSERT INTO `Products` (`Product ID`, `Product Name`, `Category`, `Unit Of Measure`, `Unit Price`, `QUantity In Stock`, `Supplier ID`) VALUES ('P122', 'Herbstar 200 SL', 'Non selective', '10litres', 34900.00, 40, 'S010');
INSERT INTO `Products` (`Product ID`, `Product Name`, `Category`, `Unit Of Measure`, `Unit Price`, `QUantity In Stock`, `Supplier ID`) VALUES ('P123', 'Agrozyme', 'Foliar', '500 g', 6083.00, 390, 'S001');
INSERT INTO `Products` (`Product ID`, `Product Name`, `Category`, `Unit Of Measure`, `Unit Price`, `QUantity In Stock`, `Supplier ID`) VALUES ('P124', 'Declare 500SC', 'Herbicide', '1 litre', 5900.00, 412, 'S002');
INSERT INTO `Products` (`Product ID`, `Product Name`, `Category`, `Unit Of Measure`, `Unit Price`, `QUantity In Stock`, `Supplier ID`) VALUES ('P125', 'Knockout 640 Sc', 'Insecticide', '2 Kg', 14309.00, 54, 'S003');
INSERT INTO `Products` (`Product ID`, `Product Name`, `Category`, `Unit Of Measure`, `Unit Price`, `QUantity In Stock`, `Supplier ID`) VALUES ('P126', 'Rafiki Knapsack', 'Sprayer', '16 Litres', 2800.00, 74, 'S004');
INSERT INTO `Products` (`Product ID`, `Product Name`, `Category`, `Unit Of Measure`, `Unit Price`, `QUantity In Stock`, `Supplier ID`) VALUES ('P127', 'Allwin Gold Super', 'Fertilizer', '5 Kg', 6320.00, 123, 'S005');
INSERT INTO `Products` (`Product ID`, `Product Name`, `Category`, `Unit Of Measure`, `Unit Price`, `QUantity In Stock`, `Supplier ID`) VALUES ('P128', 'Aceprid 200 WSP', 'Insecticide', '200ml', 195.00, 968, 'S006');
INSERT INTO `Products` (`Product ID`, `Product Name`, `Category`, `Unit Of Measure`, `Unit Price`, `QUantity In Stock`, `Supplier ID`) VALUES ('P129', 'Zetalin', 'Fruit Foliar', '750 g', 1300.00, 620, 'S007');
INSERT INTO `Products` (`Product ID`, `Product Name`, `Category`, `Unit Of Measure`, `Unit Price`, `QUantity In Stock`, `Supplier ID`) VALUES ('P130', 'Tunda F1 Watermelon', 'Seed', '25 g', 643.00, 790, 'S008');
INSERT INTO `Products` (`Product ID`, `Product Name`, `Category`, `Unit Of Measure`, `Unit Price`, `QUantity In Stock`, `Supplier ID`) VALUES ('P131', 'Pundamlia 850', 'Maize Seed', '2 Kg', 1056.00, 8000, 'S009');
INSERT INTO `Products` (`Product ID`, `Product Name`, `Category`, `Unit Of Measure`, `Unit Price`, `QUantity In Stock`, `Supplier ID`) VALUES ('P140', 'Solex', 'Tomato seed', '50 g', 2500.00, 260, 'S001');
-- Orders: 22 rows
INSERT INTO `Orders` (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES ('DK261', 'C7460', 'ED2022', '2026-07-02', 'Delivered');
INSERT INTO `Orders` (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES ('DK262', 'C7800', 'ED2038', '2026-08-13', 'Cancelled');
INSERT INTO `Orders` (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES ('DK263', 'C7892', 'ED3025', '2026-09-21', 'Delivered');
INSERT INTO `Orders` (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES ('DK264', 'C7896', 'ED3032', '2026-06-16', 'Pending');
INSERT INTO `Orders` (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES ('DK265', 'C7984', 'ED3037', '2026-08-24', 'Delivered');
INSERT INTO `Orders` (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES ('DK266', 'C8047', 'ED3040', '2026-07-14', 'Delivered');
INSERT INTO `Orders` (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES ('DK267', 'C8082', 'ED3044', '2026-09-08', 'Delivered');
INSERT INTO `Orders` (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES ('DK268', 'C8083', 'ED3055', '2026-10-13', 'Pending');
INSERT INTO `Orders` (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES ('DK269', 'C8092', 'ED3059', '2026-10-15', 'Delivered');
INSERT INTO `Orders` (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES ('DK2610', 'C8184', 'ED3067', '2026-09-22', 'Delivered');
INSERT INTO `Orders` (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES ('DK2611', 'C8490', 'ED3070', '2026-06-24', 'Delivered');
INSERT INTO `Orders` (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES ('DK2612', 'C7460', 'ED3090', '2026-06-09', 'Delivered');
INSERT INTO `Orders` (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES ('DK2613', 'C7460', 'ED2019', '2026-08-18', 'Delivered');
INSERT INTO `Orders` (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES ('DK2614', 'C7800', 'ED2022', '2026-09-07', 'Delivered');
INSERT INTO `Orders` (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES ('DK2615', 'C7892', 'ED2038', '2026-08-12', 'Delivered');
INSERT INTO `Orders` (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES ('DK2616', 'C7896', 'ED3025', '2026-09-28', 'Cancelled');
INSERT INTO `Orders` (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES ('DK2617', 'C7984', 'ED3032', '2026-10-14', 'Pending');
INSERT INTO `Orders` (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES ('DK2618', 'C8047', 'ED3037', '2026-10-07', 'Pending');
INSERT INTO `Orders` (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES ('DK2619', 'C8082', 'ED2019', '2026-05-12', 'Delivered');
INSERT INTO `Orders` (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES ('DK2620', 'C8083', 'ED2022', '2026-06-08', 'Delivered');
INSERT INTO `Orders` (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES ('DK2621', 'C8092', 'ED2038', '2026-07-28', 'Cancelled');
INSERT INTO `Orders` (`Order ID`, `Customer ID`, `Employee ID`, `Order Date`, `Delivery Status`) VALUES ('DK2622', 'C8184', 'ED3025', '2026-11-02', 'Pending');
-- Order Details: 21 rows
INSERT INTO `Order Details` (`Order Detail ID`, `Order ID`, `Product ID`, `Quantity Ordered`, `Unit Price At Order`) VALUES ('OD6754', 'DK262', 'P113', 110, 115.00);
INSERT INTO `Order Details` (`Order Detail ID`, `Order ID`, `Product ID`, `Quantity Ordered`, `Unit Price At Order`) VALUES ('OD6855', 'DK262', 'P123', 231, 6083.00);
INSERT INTO `Order Details` (`Order Detail ID`, `Order ID`, `Product ID`, `Quantity Ordered`, `Unit Price At Order`) VALUES ('OD6956', 'DK2620', 'P140', 456, 2500.00);
INSERT INTO `Order Details` (`Order Detail ID`, `Order ID`, `Product ID`, `Quantity Ordered`, `Unit Price At Order`) VALUES ('OD7057', 'DK2621', 'P112', 890, 600.00);
INSERT INTO `Order Details` (`Order Detail ID`, `Order ID`, `Product ID`, `Quantity Ordered`, `Unit Price At Order`) VALUES ('OD7158', 'DK2622', 'P114', 567, 27647.00);
INSERT INTO `Order Details` (`Order Detail ID`, `Order ID`, `Product ID`, `Quantity Ordered`, `Unit Price At Order`) VALUES ('OD7259', 'DK263', 'P124', 432, 5900.00);
INSERT INTO `Order Details` (`Order Detail ID`, `Order ID`, `Product ID`, `Quantity Ordered`, `Unit Price At Order`) VALUES ('OD7360', 'DK264', 'P115', 234, 860.00);
INSERT INTO `Order Details` (`Order Detail ID`, `Order ID`, `Product ID`, `Quantity Ordered`, `Unit Price At Order`) VALUES ('OD7461', 'DK265', 'P125', 673, 14309.00);
INSERT INTO `Order Details` (`Order Detail ID`, `Order ID`, `Product ID`, `Quantity Ordered`, `Unit Price At Order`) VALUES ('OD7562', 'DK261', 'P116', 1227, 3100.00);
INSERT INTO `Order Details` (`Order Detail ID`, `Order ID`, `Product ID`, `Quantity Ordered`, `Unit Price At Order`) VALUES ('OD7663', 'DK2610', 'P113', 9076, 115.00);
INSERT INTO `Order Details` (`Order Detail ID`, `Order ID`, `Product ID`, `Quantity Ordered`, `Unit Price At Order`) VALUES ('OD7764', 'DK2611', 'P118', 453, 200.00);
INSERT INTO `Order Details` (`Order Detail ID`, `Order ID`, `Product ID`, `Quantity Ordered`, `Unit Price At Order`) VALUES ('OD7865', 'DK2612', 'P128', 765, 195.00);
INSERT INTO `Order Details` (`Order Detail ID`, `Order ID`, `Product ID`, `Quantity Ordered`, `Unit Price At Order`) VALUES ('OD7966', 'DK2613', 'P119', 90, 8943.00);
INSERT INTO `Order Details` (`Order Detail ID`, `Order ID`, `Product ID`, `Quantity Ordered`, `Unit Price At Order`) VALUES ('OD8067', 'DK2614', 'P129', 342, 1300.00);
INSERT INTO `Order Details` (`Order Detail ID`, `Order ID`, `Product ID`, `Quantity Ordered`, `Unit Price At Order`) VALUES ('OD8168', 'DK2615', 'P120', 576, 581.00);
INSERT INTO `Order Details` (`Order Detail ID`, `Order ID`, `Product ID`, `Quantity Ordered`, `Unit Price At Order`) VALUES ('OD8269', 'DK2616', 'P130', 987, 643.00);
INSERT INTO `Order Details` (`Order Detail ID`, `Order ID`, `Product ID`, `Quantity Ordered`, `Unit Price At Order`) VALUES ('OD8370', 'DK2617', 'P121', 3400, 456.00);
INSERT INTO `Order Details` (`Order Detail ID`, `Order ID`, `Product ID`, `Quantity Ordered`, `Unit Price At Order`) VALUES ('OD8471', 'DK2618', 'P113', 4560, 115.00);
INSERT INTO `Order Details` (`Order Detail ID`, `Order ID`, `Product ID`, `Quantity Ordered`, `Unit Price At Order`) VALUES ('OD8572', 'DK2619', 'P123', 5678, 6083.00);
INSERT INTO `Order Details` (`Order Detail ID`, `Order ID`, `Product ID`, `Quantity Ordered`, `Unit Price At Order`) VALUES ('OD8673', 'DK267', 'P140', 3421, 2500.00);
INSERT INTO `Order Details` (`Order Detail ID`, `Order ID`, `Product ID`, `Quantity Ordered`, `Unit Price At Order`) VALUES ('OD8774', 'DK268', 'P112', 321, 600.00);
