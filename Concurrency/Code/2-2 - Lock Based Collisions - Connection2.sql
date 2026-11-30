PRINT 'You tried to run the entire file'
GO
USE MattersOfConcurrency;
GO
SELECT CONCAT('(',@@SPID,')')
GO
:EXIT


-------------------------------------------------
-- Scenario 1:  Reader (1) Versus (*) Reader (2)
-------------------------------------------------

--What will happen?

IF @@TRANCOUNT > 0
    ROLLBACK; --make sure there's no other open transactions

SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

BEGIN TRANSACTION;

SELECT *
FROM   Demo.SingleTable;
GO

--stop 

--****************************************************************
--****************************************************************

ROLLBACK;
GO

----------------------------------------------------------------
-- Scenario 2:  (*) Reader (1) Versus Reader (2) WITH XLOCK hint
----------------------------------------------------------------

IF @@TRANCOUNT > 0
    ROLLBACK; --make sure there's no open transactions

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

BEGIN TRANSACTION;

SELECT *
FROM   Demo.SingleTable;
GO

--stop

--****************************************************************
--****************************************************************

ROLLBACK;
GO

-------------------------------------------------
-- Scenario 3a:  (*) Writer (1) Reader (2)
--             Using READ UNCOMMITTED
-------------------------------------------------

IF @@TRANCOUNT > 0
    ROLLBACK; --make sure there's no open transactions

SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN TRANSACTION;

SELECT *
FROM   Demo.SingleTable
WHERE  Value = 'Fred';
GO

--stop (bud don't change connection)

--then continue, leave the other connection transaction open

ROLLBACK; 
GO

-------------------------------------------------
-- Scenario 3:  (*) Writer (1) Reader (2)
--             Using READ COMMITTED, Try all of the other rows
-------------------------------------------------

IF @@TRANCOUNT > 0
    ROLLBACK; --make sure there's no open transactions

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

BEGIN TRANSACTION;

SELECT *
FROM   Demo.SingleTable
WHERE  Value = 'Barney';
GO

--stop and rollback,  then add the index (in other window) 
--come back and try again and show what happens

--****************************************************************
--****************************************************************

ROLLBACK;
GO



--NOTE: Later, we will see READ COMMITTED SNAPSHOT setting that would
--eliminate the blocking, but would NOT eliminate the performance issues



---------------------------------------------------
---- Scenario 4:  (*) Reader (1) Writer (2)
---------------------------------------------------
--if @@trancount > 0 ROLLBACK --make sure there's no open transactions
--SET TRANSACTION ISOLATION LEVEL READ COMMITTED
--BEGIN TRANSACTION

----part 1
--UPDATE Demo.SingleTable
--SET    Value = UPPER(Value)
--WHERE  Value = 'Fred'
--GO

----stop, then go query the rest of the rows currently in table

----part 2
--INSERT INTO Demo.SingleTable(Value)
--VALUES ('AlternateFred'),('AlternateBarney')

----stop, then go try to run part 2 query again... 

--ROLLBACK 
--GO

-------------------------------------------------
-- Scenario 5:  (*) Reader (1) Writer (2)
-------------------------------------------------

IF @@TRANCOUNT > 0
    ROLLBACK; --make sure there's no open transactions

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

BEGIN TRANSACTION;

--part 1, create and then commit changes
INSERT INTO Demo.SingleTable(Value)
VALUES('AlternateFred'), ('AlternateBarney');

COMMIT;
GO

--stop

--****************************************************************
--****************************************************************

--part 2

BEGIN TRANSACTION;

UPDATE Demo.SingleTable
SET    Value = UPPER(Value)
WHERE  Value = 'Fred';

--stop

--****************************************************************
--****************************************************************


ROLLBACK;

---------------------------------------------------
---- Scenario 6:  (*) Reader (1) Writer (2)
---------------------------------------------------
--if @@trancount > 0 ROLLBACK --make sure there's no open transactions
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
--BEGIN TRANSACTION

----part 1
--INSERT INTO Demo.SingleTable(Value)
--VALUES ('AlternateFred'),('AlternateBarney')

----stop

--ROLLBACK
--GO

-------------------------------------------------
-- Scenario 7/8:  Foreign Keys and Isolation Levels
-------------------------------------------------
IF @@TRANCOUNT > 0
    ROLLBACK; --make sure there's no open transactions

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

BEGIN TRANSACTION;

UPDATE Demo.Person
SET    Name = UPPER(Name); --show locks

SELECT *
FROM   Demo.Person;

--stop
ROLLBACK;
GO

-------------------------------------------------
-- Scenario 9a:  Foreign Keys   - CASCADE
-------------------------------------------------

IF @@TRANCOUNT > 0
    ROLLBACK; --make sure there's no open transactions

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

BEGIN TRANSACTION;

UPDATE Demo.Interaction --this tries to use the locked row 
SET    PersonId = 14 --The personID for Arnold (select * from demo.person where personId =14)
WHERE  InteractionId = 1;

--stop
ROLLBACK;
GO

--can't even view this row
select * from demo.person where personId =14


--stop
ROLLBACK;
GO


-------------------------------------------------
-- Scenario 10:  (*) Writer (1) Reader (2)
--				show the change with READ COMMITTED SNAPSHOT
-------------------------------------------------
USE MattersOfConcurrency;
GO

IF @@TRANCOUNT > 0
    ROLLBACK; --make sure there's no open transactions

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

BEGIN TRANSACTION;

SELECT *
FROM   Demo.SingleTable;
GO

--stop

ROLLBACK;
GO

-------------------------------------------------
-- Scenario 11:  Deadlock
-------------------------------------------------

USE MattersOfConcurrency;

IF @@TRANCOUNT > 0
    ROLLBACK; --make sure there's no open transactions

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

BEGIN TRANSACTION;

--part 1
UPDATE Demo.Person
SET    Name = LOWER(Name)
WHERE  Name = 'Arnold';

--stop, go to other connection

--part 2
UPDATE Demo.Person
SET    Name = UPPER(Name)
WHERE  Name = 'Fred';

--stop
ROLLBACK;