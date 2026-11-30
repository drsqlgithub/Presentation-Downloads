
/*
CREATE TABLE Demo.SingleTable
(
    SingleTableId int         IDENTITY(1, 1) CONSTRAINT PKSingleTable PRIMARY KEY,
    Value         varchar(100),                                                                --*******no key on value for demo purposes******
    Padding       char(4000)  CONSTRAINT DFTLSingleTable_Padding DEFAULT(REPLICATE('a', 4000)) --so all rows not on single page

)
*/

/*
CREATE TABLE Demo.Person
(
    PersonId int          NOT NULL IDENTITY(1, 1) CONSTRAINT PKPerson PRIMARY KEY,
    Name     varchar(100) CONSTRAINT AKPerson UNIQUE,
)
CREATE TABLE Demo.Interaction
(
    InteractionId   int          IDENTITY(1, 1) CONSTRAINT PKInteraction PRIMARY KEY,
    Subject         nvarchar(20),
    Message         nvarchar(100),
    InteractionTime datetime2(0),
    PersonId        int          CONSTRAINT FKInteraction$References$Demo_Person REFERENCES Demo.Person(PersonId),
    CONSTRAINT AKInteraction UNIQUE
    (
        PersonId,
        Subject,
        Message)
)
*/
use MattersOfConcurrency;

SELECT 'Demo.SingleTable';
SELECT *
FROM   Demo.SingleTable AS ST;


SELECT 'Demo.Person and Demo.Interaction';
SELECT *
FROM   Demo.Person;

SELECT *
FROM   Demo.Interaction
GO


/*
CREATE TABLE dbo.OptimizedLockingDemo
(
    OptimizedLockingDemoId int NOT NULL PRIMARY KEY,
    SomeValue VARCHAR(10) NOT NULL,
    --padding to make more real data size
    Padding CHAR(1000) DEFAULT 'padding' 
);
*/

SELECT'dbo.OptimizedLockingDemo'
SELECT *
FROM   dbo.OptimizedLockingDemo AS OLD