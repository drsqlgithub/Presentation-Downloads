use MattersOfConcurrency;

/*
create table Demo.SingleTable
(
	singleTableId int identity(1,1) CONSTRAINT PKsingleTable PRIMARY KEY,
	value varchar(100) CONSTRAINT AKsingleTable UNIQUE,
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

SELECT *
FROM   dbo.OptimizedLockingDemo AS OLD