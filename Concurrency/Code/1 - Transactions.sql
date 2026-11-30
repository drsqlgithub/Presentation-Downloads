USE MattersOfConcurrency
GO

/*
create table Demo.SingleTable
(
	singleTableId int identity(1,1) CONSTRAINT PKsingleTable PRIMARY KEY,
	value varchar(100) CONSTRAINT AKsingleTable UNIQUE
)
*/

--Description: ROLLBACK DEMO
BEGIN TRANSACTION
GO
SELECT 'Before Delete', *
FROM   Demo.SingleTable
GO
DELETE FROM Demo.SingleTable
GO
SELECT 'After Delete',*
FROM   Demo.SingleTable
GO
ROLLBACK TRANSACTION
GO
SELECT 'After Rollback',*
FROM   Demo.SingleTable
GO


--Description: Savepoint DEMO
BEGIN TRANSACTION
GO
SELECT 'Before Delete', *
FROM   Demo.SingleTable
GO
--add a new row
INSERT INTO Demo.SingleTable
( Value, Padding )
VALUES
(   'Stoney', DEFAULT )
GO
--18 rows with 18 being Stoney
SELECT 'After Insert', *
FROM   Demo.SingleTable
GO
--start the transaction
SAVE TRANSACTION Savepoint1
GO
--delete all the data in the table
DELETE FROM Demo.SingleTable
GO
--this deletes the data in the table, including Stoney
SELECT 'After Delete',*
FROM   Demo.SingleTable
GO
--Now rollback just this segment
ROLLBACK TRANSACTION Savepoint1
GO
--all 18 ar back
SELECT 'After Savepoint Rollback',*
FROM   Demo.SingleTable
GO
--roll it all back
ROLLBACK TRANSACTION
GO

--original example data is restored (if not because you
--tried other stuff, and you are continuing on, rebuild the database)
SELECT 'After Rollback',*
FROM   Demo.SingleTable
GO




--Autonomous Transaction
--Description: IDENTITY is not rolled back
BEGIN TRANSACTION
GO
INSERT INTO Demo.SingleTable(Value)
VALUES ('Not From Bedrock');

SELECT SCOPE_IDENTITY()
GO
ROLLBACK TRANSACTION
GO
INSERT INTO Demo.SingleTable(Value)
VALUES ('Perry_Masonite');
go
SELECT SCOPE_IDENTITY()
GO
SELECT *
FROM   Demo.SingleTable
ORDER  BY SingleTableId DESC
GO

--Clean up
DELETE FROM Demo.SingleTable
WHERE Value = 'Perry_Masonite';


--Nested Transaction
--Description: IDENTITY is not rolled back
BEGIN TRANSACTION
INSERT INTO Demo.SingleTable ( Value, Padding )
VALUES ('Stoney', DEFAULT )
GO
BEGIN TRANSACTION
INSERT INTO Demo.SingleTable ( Value, Padding )
VALUES ('Stoney1', DEFAULT )
GO
BEGIN TRANSACTION
INSERT INTO Demo.SingleTable ( Value, Padding )
VALUES ('Stoney2', DEFAULT )
GO
BEGIN TRANSACTION
INSERT INTO Demo.SingleTable ( Value, Padding )
VALUES ('Stoney3', DEFAULT )
GO
BEGIN TRANSACTION
INSERT INTO Demo.SingleTable ( Value, Padding )
VALUES ('Stoney4', DEFAULT )
GO
BEGIN TRANSACTION
INSERT INTO Demo.SingleTable ( Value, Padding )
VALUES ('Stoney5', DEFAULT )
GO

SELECT @@TRANCOUNT
GO
ROLLBACK --one rollback
GO
SELECT @@TRANCOUNT --now it is 0
GO
