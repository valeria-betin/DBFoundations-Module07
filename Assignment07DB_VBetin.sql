--*************************************************************************--
-- Title: Assignment07
-- Author: VBetin
-- Desc: This file demonstrates how to use Functions
-- Change Log: When,Who,What
-- November 26, 2025,VBetin,Created File
--**************************************************************************--
Begin Try
	Use Master;
	If Exists(Select Name From SysDatabases Where Name = 'Assignment07DB_VBetin')
	 Begin 
	  Alter Database [Assignment07DB_VBetin] set Single_user With Rollback Immediate;
	  Drop Database Assignment07DB_VBetin;
	 End
	Create Database Assignment07DB_VBetin;
End Try
Begin Catch
	Print Error_Number();
End Catch
go
Use Assignment07DB_VBetin;

-- Create Tables (Module 01)-- 
Create Table Categories
([CategoryID] [int] IDENTITY(1,1) NOT NULL 
,[CategoryName] [nvarchar](100) NOT NULL
);
go

Create Table Products
([ProductID] [int] IDENTITY(1,1) NOT NULL 
,[ProductName] [nvarchar](100) NOT NULL 
,[CategoryID] [int] NULL  
,[UnitPrice] [money] NOT NULL
);
go

Create Table Employees -- New Table
([EmployeeID] [int] IDENTITY(1,1) NOT NULL 
,[EmployeeFirstName] [nvarchar](100) NOT NULL
,[EmployeeLastName] [nvarchar](100) NOT NULL 
,[ManagerID] [int] NULL  
);
go

Create Table Inventories
([InventoryID] [int] IDENTITY(1,1) NOT NULL
,[InventoryDate] [Date] NOT NULL
,[EmployeeID] [int] NOT NULL
,[ProductID] [int] NOT NULL
,[ReorderLevel] int NOT NULL -- New Column 
,[Count] [int] NOT NULL
);
go

-- Add Constraints (Module 02) -- 
Begin  -- Categories
	Alter Table Categories 
	 Add Constraint pkCategories 
	  Primary Key (CategoryId);

	Alter Table Categories 
	 Add Constraint ukCategories 
	  Unique (CategoryName);
End
go 

Begin -- Products
	Alter Table Products 
	 Add Constraint pkProducts 
	  Primary Key (ProductId);

	Alter Table Products 
	 Add Constraint ukProducts 
	  Unique (ProductName);

	Alter Table Products 
	 Add Constraint fkProductsToCategories 
	  Foreign Key (CategoryId) References Categories(CategoryId);

	Alter Table Products 
	 Add Constraint ckProductUnitPriceZeroOrHigher 
	  Check (UnitPrice >= 0);
End
go

Begin -- Employees
	Alter Table Employees
	 Add Constraint pkEmployees 
	  Primary Key (EmployeeId);

	Alter Table Employees 
	 Add Constraint fkEmployeesToEmployeesManager 
	  Foreign Key (ManagerId) References Employees(EmployeeId);
End
go

Begin -- Inventories
	Alter Table Inventories 
	 Add Constraint pkInventories 
	  Primary Key (InventoryId);

	Alter Table Inventories
	 Add Constraint dfInventoryDate
	  Default GetDate() For InventoryDate;

	Alter Table Inventories
	 Add Constraint fkInventoriesToProducts
	  Foreign Key (ProductId) References Products(ProductId);

	Alter Table Inventories 
	 Add Constraint ckInventoryCountZeroOrHigher 
	  Check ([Count] >= 0);

	Alter Table Inventories
	 Add Constraint fkInventoriesToEmployees
	  Foreign Key (EmployeeId) References Employees(EmployeeId);
End 
go

-- Adding Data (Module 04) -- 
Insert Into Categories 
(CategoryName)
Select CategoryName 
 From Northwind.dbo.Categories
 Order By CategoryID;
go

Insert Into Products
(ProductName, CategoryID, UnitPrice)
Select ProductName,CategoryID, UnitPrice 
 From Northwind.dbo.Products
  Order By ProductID;
go

Insert Into Employees
(EmployeeFirstName, EmployeeLastName, ManagerID)
Select E.FirstName, E.LastName, IsNull(E.ReportsTo, E.EmployeeID) 
 From Northwind.dbo.Employees as E
  Order By E.EmployeeID;
go

Insert Into Inventories
(InventoryDate, EmployeeID, ProductID, [Count], [ReorderLevel]) -- New column added this week
Select '20170101' as InventoryDate, 5 as EmployeeID, ProductID, UnitsInStock, ReorderLevel
From Northwind.dbo.Products
UNIOn
Select '20170201' as InventoryDate, 7 as EmployeeID, ProductID, UnitsInStock + 10, ReorderLevel -- Using this is to create a made up value
From Northwind.dbo.Products
UNIOn
Select '20170301' as InventoryDate, 9 as EmployeeID, ProductID, abs(UnitsInStock - 10), ReorderLevel -- Using this is to create a made up value
From Northwind.dbo.Products
Order By 1, 2
go


-- Adding Views (Module 06) -- 
Create View vCategories With SchemaBinding
 AS
  Select CategoryID, CategoryName From dbo.Categories;
go
Create View vProducts With SchemaBinding
 AS
  Select ProductID, ProductName, CategoryID, UnitPrice From dbo.Products;
go
Create View vEmployees With SchemaBinding
 AS
  Select EmployeeID, EmployeeFirstName, EmployeeLastName, ManagerID From dbo.Employees;
go
Create View vInventories With SchemaBinding 
 AS
  Select InventoryID, InventoryDate, EmployeeID, ProductID, ReorderLevel, [Count] From dbo.Inventories;
go

-- Show the Current data in the Categories, Products, and Inventories Tables
Select * From vCategories;
go
Select * From vProducts;
go
Select * From vEmployees;
go
Select * From vInventories;
go

/********************************* Questions and Answers *********************************/
Print
'NOTES------------------------------------------------------------------------------------ 
 1) You must use the BASIC views for each table.
 2) To make sure the Dates are sorted correctly, you can use Functions in the Order By clause!
------------------------------------------------------------------------------------------'
-- Question 1 (5% of pts):
-- Show a list of Product names and the price of each product.
-- Use a function to format the price as US dollars.
-- Order the result by the product name.

/*
PREP WORK

Select
	P.ProductName,
	UnitPrice

From vProducts as P

Order By ProductName;

--Format UnitPrice as USD

	Select * From VProducts
	Select ProductName, UnitPrice From VProducts
	Select ProductName, '$' + UnitPrice From VProducts --doesn't work, can't take a string and add it to a number, would have to convert to string
	Select ProductName, '$' + Cast (UnitPrice as varchar(100))From VProducts -- cast data
	Select ProductName, '$' + str(UnitPrice, 10, 2)From VProducts --string fxn
	Select ProductName, '$' + ltrim(str(UnitPrice, 10, 2))From VProducts --string fxn + left trim
	--or you can use the FORMAT function
		-- 'C' = Currency: $1,234.50
			USD = 'en-us'
			GBP = 'en-GB'
			CAN = 'en-CA'
			EUR = 'de-DE' ; 'fr-FR'; 'es-ES', etc
		-- 'N' = Number w.commas: 1,234.50
		-- 'P' = percent: 123,450.00%
		-- 'D' = decimal (int only): 1234
		-- 'F' = fixed-point: 1234.50

Select
	P.ProductName,
	UnitPrice = Format(P.UnitPrice, 'C', 'en-us')
From vProducts as P
Order By ProductName;

*/

-- <Put Your Code Here> --

Select
	P.ProductName,
	UnitPrice = Format(P.UnitPrice, 'C', 'en-us')
From vProducts as P
Order By P.ProductName;
go

-- Question 2 (10% of pts): 
-- Show a list of Category and Product names, and the price of each product.
-- Use a function to format the price as US dollars.
-- Order the result by the Category and Product.

/*
PREP WORK
			--1 LOOK AT ALL DATA--
					Select * From vCategories;
					Select * From vProducts;

			--2 LOOK AT JUST THE DATA WE WANT--
					Select CategoryName From vCategories;
					Select ProductName, UnitPrice From vProducts;

			--3 COMBINE RESULTS--
					Select C.CategoryName, P.ProductName, UnitPrice
					 From vCategories as C Inner Join vProducts as P 
					  On C.CategoryID = P.CategoryID;

			--4 ORDER BY RESULTS--
					Select C.CategoryName, P.ProductName, UnitPrice
					 From vCategories as C Inner Join vProducts as P 
					  On C.CategoryID = P.CategoryID
					Order By CategoryName, ProductName;

			--FORMAT UnitPrice as USD--
					Select C.CategoryName, P.ProductName, UnitPrice = Format (P.UnitPrice, 'C', 'en-us')
					 From vCategories as C Inner Join vProducts as P 
					  On C.CategoryID = P.CategoryID
					Order By CategoryName, ProductName;
*/

-- <Put Your Code Here> --
Select 
	C.CategoryName, 
	P.ProductName, 
	UnitPrice = Format (P.UnitPrice, 'C', 'en-us')
From vCategories as C 
	Inner Join vProducts as P 
      On C.CategoryID = P.CategoryID
Order By CategoryName, ProductName;
go

-- Question 3 (10% of pts): 
-- Use functions to show a list of Product names, each Inventory Date, and the Inventory Count.
-- Format the date like 'January, 2017'.
-- Order the results by the Product and Date.

/*
PREP WORK
			--1 LOOK AT ALL DATA--
					Select * From vProducts;
					Select * From vInventories;

			--2 LOOK AT JUST THE DATA WE WANT--
					Select ProductName From vProducts;
					Select InventoryDate, InventoryCount From vInventories

			--3 COMBINE RESULTS--
					Select P.ProductName,
					[InventoryDate],
					[InventoryCount] = I.[Count] -- column name is Count, there is not InventoryCount, so we have to make it
					 From vProducts as P Inner Join vInventories as I 
					  On P.ProductID = I.ProductID

			--4 ORDER BY RESULTS--
					Select P.ProductName,
					[InventoryDate],
					[InventoryCount] = I.[Count]
					 From vProducts as P Inner Join vInventories as I 
					  On P.ProductID = I.ProductID
					Order By ProductName, [InventoryDate];

			--FORMAT date like 'January, 2017'--
					-- DateName (Month, column name) + ', ' + DateName(Year, column name) = Month, YYYY = January, 2017

					Select 
					P.ProductName, 
					[InventoryDate] = DateName (Month, I.InventoryDate) + ', ' + DateName(Year, I.InventoryDate),
					[InventoryCount] = I.[Count]
					 From vProducts as P Inner Join vInventories as I 
					  On P.ProductID = I.ProductID
					Order By ProductName, [InventoryDate];

			--use CAST to SORT BY InventoryDate as above is currently alphabetical--
					Select 
					P.ProductName, 
					[InventoryDate] = DateName (Month, I.InventoryDate) + ', ' + DateName(Year, I.InventoryDate),
					[InventoryCount] = I.[Count]
					 From vProducts as P Inner Join vInventories as I 
					  On P.ProductID = I.ProductID
					Order By 
						ProductName,
						CAST ([InventoryDate] AS DATE);
*/

-- <Put Your Code Here> --
Select 
	P.ProductName, 
	[InventoryDate] = DateName (Month, I.InventoryDate) + ', ' + DateName(Year, I.InventoryDate),
	[InventoryCount] = I.[Count]
From vProducts as P 
	Inner Join vInventories as I 
	  On P.ProductID = I.ProductID
Order By
	ProductName,
	CAST ([InventoryDate] AS DATE);
go

-- Question 4 (10% of pts): 
-- CREATE A VIEW called vProductInventories. 
-- Shows a list of Product names, each Inventory Date, and the Inventory Count. 
-- Format the date like 'January, 2017'.
-- Order the results by the Product and Date.

/*
PREP WORK
--this question request a view of the same data request as above. So take your query from above.
		Select 
			P.ProductName, 
			[InventoryDate] = DateName (Month, I.InventoryDate) + ', ' + DateName(Year, I.InventoryDate),
			[InventoryCount] = I.[Count]
		From vProducts as P 
			Inner Join vInventories as I 
			  On P.ProductID = I.ProductID
		Order By
			ProductName,
			CAST ([InventoryDate] AS DATE);
		go
		
			--you will use that to create your view:
					Create
					View vProductInventories
					As
					  Select Top 1000000 -- percent ignores ORDER BY so use top 
					PASTE YOUR QUERY FROM ABOVE HERE
*/

-- <Put Your Code Here> --
Create -- Drop
View vProductInventories
As
  Select Top 1000000
	P.ProductName,
	[InventoryDate] = DateName (Month, I.InventoryDate) + ', ' + DateName(Year, I.InventoryDate),
	[InventoryCount] = I.[Count]
  From vProducts as P
	Inner Join vInventories as I
	  On P.ProductID = I.ProductID
Order By P.ProductName, CAST ([InventoryDate] AS DATE);
go

-- Check that it works: Select * From vProductInventories;
Select * From vProductInventories;
go

-- Question 5 (10% of pts): 
-- CREATE A VIEW called vCategoryInventories. 
-- Shows a list of Category names, Inventory Dates, and a TOTAL Inventory Count BY CATEGORY
-- Format the date like 'January, 2017'.
-- Order the results by the Product and Date.

/*
PREP WORK
			--1 LOOK AT ALL DATA--
					Select * From vCategories;
					Select * From vProducts;
					Select * From vInventories;

			--2 LOOK AT JUST THE DATA WE WANT--
					Select CategoryName From vCategories;
					Select InventoryDate, TotalInventoryCountbyCategory From vInventories

			--3 COMBINE RESULTS--
					Select 
					C.CategoryName,
					[InventoryDate],
					[InventoryCountbyCategory] -- will need to update the total count as sum
					 From vCategories as C 
						Inner Join vProducts as P
							On C.CategoryID = P.CategoryID
						Inner Join vInventories as I
							On P.ProductID = I.ProductID

			--4 ORDER BY RESULTS--
					Select 
					C.CategoryName,
					[InventoryDate],
					[InventoryCountbyCategory] -- will need to update the total count as sum
					 From vCategories as C 
						Inner Join vProducts as P
							On C.CategoryID = P.CategoryID
						Inner Join vInventories as I
							On P.ProductID = I.ProductID
					Order By CategoryName, [InventoryDate];

			--FORMAT date like 'January, 2017'--
					-- DateName (Month, column name) + ', ' + DateName(Year, column name) = Month, YYYY = January, 2017

					Select 
					C.CategoryName,
					[InventoryDate] = DateName (Month, I.InventoryDate) + ', ' + DateName(Year, I.InventoryDate),
					[InventoryCountbyCategory] = Sum (I.[Count]) -- sum will require group by!
					 From vCategories as C 
						Inner Join vProducts as P
							On C.CategoryID = P.CategoryID
						Inner Join vInventories as I
							On P.ProductID = I.ProductID
					Order By CategoryName, [InventoryDate];

			--use CAST to SORT BY InventoryDate as above is currently alphabetical--
			--GROUP BY Category + Inventory Date--

					Select 
					C.CategoryName,
					[InventoryDate] = DateName (Month, I.InventoryDate) + ', ' + DateName(Year, I.InventoryDate),
					[InventoryCountbyCategory] = Sum (I.[Count])
					 From vCategories as C 
						Inner Join vProducts as P
							On C.CategoryID = P.CategoryID
						Inner Join vInventories as I
							On P.ProductID = I.ProductID
					Group By
						C.CategoryName,
						[InventoryDate]
					Order By 
						C.CategoryName,
						CAST ([InventoryDate] AS DATE);

			--Create a VIEW--
					Create -- Drop
					View vCategoryInventories
					As
					Select Top 1000000
					C.CategoryName,
					[InventoryDate] = DateName (Month, I.InventoryDate) + ', ' + DateName(Year, I.InventoryDate),
					[InventoryCountbyCategory] = Sum (I.[Count])
					 From vCategories as C 
						Inner Join vProducts as P
							On C.CategoryID = P.CategoryID
						Inner Join vInventories as I
							On P.ProductID = I.ProductID
					Group by
						C.CategoryName,
						[InventoryDate]
					Order By 
						C.CategoryName,
						CAST ([InventoryDate] AS DATE);
					go
*/

-- <Put Your Code Here> --
Create -- Drop
View vCategoryInventories
As
Select Top 1000000
C.CategoryName,
[InventoryDate] = DateName (Month, I.InventoryDate) + ', ' + DateName(Year, I.InventoryDate),
[InventoryCountbyCategory] = Sum (I.[Count])
	From vCategories as C 
	Inner Join vProducts as P
		On C.CategoryID = P.CategoryID
	Inner Join vInventories as I
		On P.ProductID = I.ProductID
Group by
	C.CategoryName,
	[InventoryDate]
Order By 
	C.CategoryName,
	CAST ([InventoryDate] AS DATE);
go
-- Check that it works: Select * From vCategoryInventories;
Select * From vCategoryInventories;
go

-- Question 6 (10% of pts): 
-- CREATE ANOTHER VIEW called vProductInventoriesWithPreviouMonthCounts. 
-- Show a list of Product names, Inventory Dates, Inventory Count, AND the Previous Month Count.
-- Use functions to set any January NULL counts to zero. 
-- Order the results by the Product and Date. 
-- This new view must use your vProductInventories view.

/*
PREP WORK
			--1 LOOK AT ALL DATA--
					Select * From vProducts;
					Select * From vInventories;
					Select * From vProductInventories;
					
			--2 LOOK AT JUST THE DATA WE WANT--
					Select ProductName From vProductInventories;
					Select InventoryDate, InventoryCount From vProductInventories;
					
					[PreviousMonthCount]-- will need to calculate using Lag function and IsNull using fields from vProductInventories

			--3 COMBINE RESULTS--
					Select 
					ProductName,
					[InventoryDate],
					[InventoryCount],
					[PreviousMonthCount] -- will need to calculate using Lag function and IsNull to set any January NULL counts to 0
					 From vProductInventories


			--4 ORDER BY RESULTS--
					Select 
					ProductName,
					[InventoryDate],
					[InventoryCount],
					[PreviousMonthCount] -- will need to calculate using Lag fxn to count prev. mo
					 From vProductInventories
					Order By ProductName, CAST ([InventoryDate] AS DATE);

			--FORMAT [PreviousMonthCount]--
					-- IIF () to set January InventoryDate to 0
						--IIF(InventoryDate Like ('January%'), 0 
					-- IsNull() to declare that anything null is set to 0  
					-- lag to pull in previous month and compare
						--lag works with over: define what you're looking for, which is Inventory Count
						--then tell it Over the Year, by ProductName
											
			[PreviousMonthCount] = IIF (
									InventoryDate Like ('January%'), 0 
									, IsNull (Lag(InventoryCount) Over (Order by ProductName, Year (InventoryDate)),0))

					Select 
					ProductName,
					[InventoryDate],
					[InventoryCount],
					[PreviousMonthCount] = IIF(InventoryDate Like ('January%'), 0, IsNull (Lag(InventoryCount) Over (Order by ProductName, Year (InventoryDate)),0))
					 From vProductInventories
					Order By ProductName, CAST ([InventoryDate] AS DATE);

			--Create a VIEW--
					Create -- Drop
					View vProductInventoriesWithPreviousMonthCounts
					As
					Select Top 1000000
					ProductName,
					[InventoryDate],
					[InventoryCount],
					[PreviousMonthCount] = IIF(InventoryDate Like ('January%'), 0, IsNull (Lag(InventoryCount) Over (Order by ProductName, Year (InventoryDate)),0))
					 From vProductInventories
					Order By 
						ProductName,
						CAST ([InventoryDate] AS DATE);
					go
*/

-- <Put Your Code Here> --
Create -- Drop
View vProductInventoriesWithPreviousMonthCounts
As
Select Top 1000000
	ProductName,
	[InventoryDate],
	[InventoryCount],
	[PreviousMonthCount] = IIF(InventoryDate Like ('January%'), 0, IsNull (Lag(InventoryCount) Over (Order by ProductName, Year (InventoryDate)),0))
From vProductInventories 
Order By 
	ProductName,
	CAST ([InventoryDate] AS DATE);
go

-- Check that it works: Select * From vProductInventoriesWithPreviousMonthCounts;
Select * From vProductInventoriesWithPreviousMonthCounts;
go

-- Question 7 (15% of pts): 
-- CREATE a VIEW called vProductInventoriesWithPreviousMonthCountsWithKPIs.
-- Show columns for the Product names, Inventory Dates, Inventory Count, Previous Month Count. 
-- The Previous Month Count is a KPI. The result can show only KPIs with a value of either 1, 0, or -1. 
-- Display months with increased counts as 1, same counts as 0, and decreased counts as -1. 
-- Varify that the results are ordered by the Product and Date.

/*
PREP WORK
			--1 LOOK AT ALL DATA--
					Select * From vProducts;
					Select * From vInventories;
					Select * From vProductInventoriesWithPreviousMonthCounts

			--2 LOOK AT JUST THE DATA WE WANT--
					Select ProductName From vProductInventoriesWithPreviousMonthCounts;
					Select InventoryDate, InventoryCount, [PreviousMonthCount] From vProductInventoriesWithPreviousMonthCounts;
					
					[CountVsPreviousCountKPI] -- will need to establish parameters using fields
													from vProductInventoriesWithPreviousMonthCounts

			--3 COMBINE RESULTS--
					Select 
					ProductName,
					[InventoryDate],
					[InventoryCount],
					[PreviousMonthCount],
					[CountVsPreviousCountKPI] -- will need to establish [CountVsPreviousCountKPI] parameters
					 From vProductInventoriesWithPreviousMonthCounts;

			--4 ORDER BY RESULTS--
					Select 
					ProductName,
					[InventoryDate],
					[InventoryCount],
					[PreviousMonthCount],
					[CountVsPreviousCountKPI] -- will need to establish parameters for comparison
					 From vProductInventoriesWithPreviousMonthCounts
					Order By ProductName, CAST ([InventoryDate] AS DATE);

			--FORMAT [CountVsPreviousCountKPI]--
					-- IsNull() to declare that anything null is set to 0
					-- will need to establish [CountVsPreviousCountKPI] parameters 
					-- by comparing [InventoryCount] to [PreviousMonthCount]
					-- use the Case () function to compare
						-- When [InventoryCount] > [PreviousMonthCount] Then 1
						-- When [InventoryCount] = [PreviousMonthCount] Then 0
						-- When [InventoryCount] < [PreviousMonthCount] Then -1

			[CountVsPreviousCountKPI] = IsNull (Case
						When [InventoryCount] > [PreviousMonthCount] Then 1
						When [InventoryCount] = [PreviousMonthCount] Then 0
						When [InventoryCount] < [PreviousMonthCount] Then -1
						End, 0)

				Select 
					ProductName,
					[InventoryDate],
					[InventoryCount],
					[PreviousMonthCount],
					[CountVsPreviousCountKPI] = IsNull (Case
						When [InventoryCount] > [PreviousMonthCount] Then 1
						When [InventoryCount] = [PreviousMonthCount] Then 0
						When [InventoryCount] < [PreviousMonthCount] Then -1
						End, 0)
				From vProductInventoriesWithPreviousMonthCounts
				Order By ProductName, CAST ([InventoryDate] AS DATE);

			--Create a VIEW--
				Create -- Drop
				View vProductInventoriesWithPreviousMonthCountsWithKPIs
				As
				Select Top 1000000
					ProductName,
					[InventoryDate],
					[InventoryCount],
					[PreviousMonthCount],
					[CountVsPreviousCountKPI] = IsNull (Case
						When [InventoryCount] > [PreviousMonthCount] Then 1
						When [InventoryCount] = [PreviousMonthCount] Then 0
						When [InventoryCount] < [PreviousMonthCount] Then -1
						End, 0)
				From vProductInventoriesWithPreviousMonthCounts
				Order By ProductName, CAST ([InventoryDate] AS DATE);
					go
*/

-- <Put Your Code Here> --
Create -- Drop
View vProductInventoriesWithPreviousMonthCountsWithKPIs
As
Select Top 1000000
	ProductName,
	[InventoryDate],
	[InventoryCount],
	[PreviousMonthCount],
	[CountVsPreviousCountKPI] = IsNull (Case
		When [InventoryCount] > [PreviousMonthCount] Then 1
		When [InventoryCount] = [PreviousMonthCount] Then 0
		When [InventoryCount] < [PreviousMonthCount] Then -1
		End, 0)
From vProductInventoriesWithPreviousMonthCounts
Order By ProductName, CAST ([InventoryDate] AS DATE);
	go
-- Important: This new view must use your vProductInventoriesWithPreviousMonthCounts view!
-- Check that it works: Select * From vProductInventoriesWithPreviousMonthCountsWithKPIs;
Select * From vProductInventoriesWithPreviousMonthCountsWithKPIs
go

-- Question 8 (25% of pts): 
-- CREATE a User Defined Function (UDF) called fProductInventoriesWithPreviousMonthCountsWithKPIs.
-- Show columns for the Product names, Inventory Dates, Inventory Count, the Previous Month Count. 
-- The Previous Month Count is a KPI. The result can show only KPIs with a value of either 1, 0, or -1. 
-- Display months with increased counts as 1, same counts as 0, and decreased counts as -1. 
-- The function must use the ProductInventoriesWithPreviousMonthCountsWithKPIs view.
-- Varify that the results are ordered by the Product and Date.

/*
PREP WORK
			--1 LOOK AT ALL DATA--
					Select * From vProducts;
					Select * From vInventories;
					Select * From vProductInventoriesWithPreviousMonthCountsWithKPIs;

			--2 LOOK AT JUST THE DATA WE WANT--
					Select ProductName From vProductInventoriesWithPreviousMonthCountsWithKPIs;
					Select InventoryDate, InventoryCount, [PreviousMonthCount], [CountVsPreviousCountKPI] 
						From vProductInventoriesWithPreviousMonthCountsWithKPIs;

			--3 COMBINE RESULTS--
					Select 
					ProductName,
					[InventoryDate],
					[InventoryCount],
					[PreviousMonthCount],
					[CountVsPreviousCountKPI]  
					 From vProductInventoriesWithPreviousMonthCountsWithKPIs

			--Create a FUNCTION--
			KEY STEPS:
				(1) Give your FXN a name
						fProductInventoriesWithPreviousMonthCountsWithKPIs

				(2) List the input Parameters or arguments that your FXN will have
						--parameters must be encolsed in parenthesis and separated by commas where multiple listed.
						--all parameter names must begin with an @ symbol
					
					@KPIValue Int

				(3) Specify the return type of the FXN by using the keyword RETURNS
					Add the AS keyword and a BEGIN and END block
					
					Returns Table
					As
					--our function code goes here

				(4) Tell the function what to calculate

				(5) Tell the function to return an answer -	Return Select


				Create -- Drop
				Function fProductInventoriesWithPreviousMonthCountsWithKPIs (@KPIValue int)
				Returns Table
				As
					Return Select
							ProductName,
							[InventoryDate],
							[InventoryCount],
							[PreviousMonthCount],
							[CountVsPreviousCountKPI]  
					From vProductInventoriesWithPreviousMonthCountsWithKPIs
					Where [CountVsPreviousCountKPI] = @KPIValue;
				go
*/

-- <Put Your Code Here> --
Create -- Drop
Function fProductInventoriesWithPreviousMonthCountsWithKPIs (@KPIValue int)
Returns Table
As
	Return Select
			ProductName,
			[InventoryDate],
			[InventoryCount],
			[PreviousMonthCount],
			[CountVsPreviousCountKPI]  
	From vProductInventoriesWithPreviousMonthCountsWithKPIs
	Where [CountVsPreviousCountKPI] = @KPIValue;
go

/* Check that it works:
Select * From fProductInventoriesWithPreviousMonthCountsWithKPIs(1);
Select * From fProductInventoriesWithPreviousMonthCountsWithKPIs(0);
Select * From fProductInventoriesWithPreviousMonthCountsWithKPIs(-1);
*/
Select * From fProductInventoriesWithPreviousMonthCountsWithKPIs(1) Order By ProductName, [InventoryDate];
Select * From fProductInventoriesWithPreviousMonthCountsWithKPIs(0) Order By ProductName, [InventoryDate];
Select * From fProductInventoriesWithPreviousMonthCountsWithKPIs(-1) Order By ProductName, [InventoryDate];
go

/***************************************************************************************/