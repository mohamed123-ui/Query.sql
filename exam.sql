---q1 
SELECT
    r.Id AS ResearcherId,
    r.FirstName,
    r.MiddleName,
    r.LastName,
    p.Id AS ProjectId,
    p.Title AS ProjectTitle,
    w.Role,
    w.JoinDate
FROM Researcher r
LEFT JOIN WorksOn w
    ON r.Id = w.ResearcherId
LEFT JOIN ResearchProject p
    ON w.ProjectId = p.Id;
    --q2

    select rp.Id,
    rp.Title as titleProjet ,
    r.FirstName + ' ' + r.LastName as leadResercher
    from ResearchProject  rp
    inner join Researcher r on rp.LeaderId= r.Id
    --q3 
    select r.Id ,r.FirstName ,r.LastName,
    p.Title,
    p.Id
    from Researcher r CROSS JOIN Publication p

    -- this is cross join and slow 
    --q4
    select r.Id,s.SupervisedId ,
    r.FirstName + ' ' + r.MiddleName + ''+r.LastName as SuperviedName,s.Role,SupervisionStartDate
    from Researcher r inner join Supervises s
    on r.id=s.SupervisedId
     --q 5
    SELECT 
    r.Id,
    r.FirstName,
    r.LastName
FROM Researcher r
INNER JOIN Publication p
    ON r.Id = p.Id
WHERE NOT EXISTS (
    SELECT 1
    FROM WorksOn w
    INNER JOIN ResearchProject rp
        ON w.ProjectId = rp.Id
    WHERE w.ResearcherId = r.Id
      AND rp.Status = 'Active'
);
--q6
WITH RankedPublications AS (
    SELECT
        Id,
        Title,
        CitationCount,
        DENSE_RANK() OVER (ORDER BY CitationCount DESC) AS RankByCitations
    FROM Publication
)
SELECT
    Id,
    Title,
    CitationCount
FROM RankedPublications
WHERE RankByCitations <= 5
ORDER BY CitationCount DESC;
 --q7
 select 
 * from Researcher
 order by LastName
 offset 10 row fetch next 10 row only
 --q8
 SELECT TOP 3 *
FROM Researcher
ORDER BY LastName
SELECT *
FROM Researcher
ORDER BY LastName
OFFSET 0 ROWS FETCH NEXT 3 ROWS ONLY
--result ==  the same result
--OFFSET-FETCH: use pagenation and felxabilty 
-- top : return n of rows and simple , useful 

--q9
select Id ,
FirstName,
LastName,
Building,
ROW_NUMBER()over(  PARTITION by Building ORDER BY DateOfBirth ASC ) as  SeqInBuilding
from Researcher 

--q10
SELECT
    Title,
    Type,
    CitationCount,
    DENSE_RANK() OVER (
        PARTITION BY Type
        ORDER BY CitationCount DESC
    ) AS RankInType
FROM Publication;
--q11
SELECT
    Id,
    Title,
    Status,
    Budget,
    RANK() OVER (
        PARTITION BY Status
        ORDER BY Budget DESC
    ) AS RankWithGaps,
    DENSE_RANK() OVER (
        PARTITION BY Status
        ORDER BY Budget DESC
    ) AS RankWithoutGaps
FROM ResearchProject;

--rank(): FOR example A =10
                    --b= 10
                    --c=15
                    --a,b rank 1
                    --c rank 3
                    
--dense_rank(): for example
                  --A =10
                    --b= 10
                    --c=15
                    --a,b rank 1
                    --c rank 2 
--q12

WITH PubCounts AS (
    SELECT
        r.Id,
        r.FirstName + ' ' + r.LastName AS ResearcherName,
        COUNT(rp.Id) AS PublicationCount
    FROM Researcher r
    LEFT JOIN Publication rp
        ON r.Id = rp.Id
    GROUP BY r.Id, r.FirstName, r.LastName
)
SELECT *
FROM PubCounts;
SELECT
    Id,
    ResearcherName,
    PublicationCount,
    NTILE(4) OVER (ORDER BY PublicationCount DESC) AS GroupNumber
FROM PubCounts;


--q13
 -- from 
 -- join 
 -- where 
 -- group by 
 --having 
 -- select 
 -- order by 
 -- offest / top

 --q14
  
  --can not use group by with where  
  SELECT ResearcherId, COUNT(*) as ProjectCount
FROM WorksOn
GROUP BY ResearcherId
HAVING COUNT(*) > 2;
--this is correct answer 
--15

select Id,
 FirstName + ' ' + ISNULL(MiddleName + ' ', '') + LastName AS FullName,
 LOWER(Email) as Email,
DATEDIFF(YEAR,DateOfBirth,GETDATE()) as AgeInYears
from  Researcher

--16
 
 select Id,
 DATEDIFF(YEAR , StartDate, ISNULL(EndDate, GETDATE())) as DurationInDays,
 MONTH(StartDate) as StartMonth,
 YEAR(StartDate)as StartYear
 from ResearchProject

 --17
 select *
 from Researcher
 WHERE Email LIKE '%@university.edu';
 
 --18
 SELECT
    Id,
    FirstName,
    ISNULL(MiddleName, 'N/A') AS MiddleName,
    LastName,
    Email,
    ISNULL(CAST(RoomNumber AS VARCHAR(20)), 'N/A') AS RoomNumber
FROM Researcher;

--19
SELECT
    Id,
    Title,
    Budget,
    CASE
        WHEN Budget < 50000 THEN 'Small'
        WHEN Budget BETWEEN 50000 AND 150000 THEN 'Medium'
        ELSE 'Large'
    END AS BudgetCategory
FROM ResearchProject;
--20


SELECT
    r.Id,
    r.FirstName + ' ' + r.LastName AS ResearcherName,
    SUM(p.Budget) AS TotalManagedBudget
FROM Researcher r
INNER JOIN ResearchProject p
    ON p.LeaderId = r.Id
GROUP BY r.Id, r.FirstName, r.LastName;
--21
select 
Building ,
COUNT(*) as NumberResercher
from Researcher
group by Building 
having count(*) >3

--22
select [Type],
avg(CitationCount) as AvgCitationCount
,
sum(CitationCount) as SumCitationCount,
count(*) as NumberCount
from Publication 
group by [Type] 
having avg (CitationCount)> 50

--23
SELECT
    ResearcherId,
    COUNT(ProjectId) AS ProjectCount,
    SUM(HoursPerWeek) AS TotalHours
FROM WorksOn
GROUP BY ResearcherId
HAVING COUNT(ProjectId) > 2
   AND SUM(HoursPerWeek) > 60;
    
    --24
    select * 
    from ResearchProject
   where Budget >(
   select 
   AVG(Budget)
from ResearchProject
   )
   --25
   WITH PubCounts AS (
    SELECT
        r.Id,
        r.Building,
        COUNT(rp.Id) AS PubCount
    FROM Researcher r
    LEFT JOIN Publication rp
        ON r.Id = rp.Id
    GROUP BY r.Id, r.Building
)
SELECT *
FROM PubCounts pc
WHERE pc.PubCount > (
    SELECT AVG(pc2.PubCount)
    FROM PubCounts pc2
    WHERE pc2.Building = pc.Building
);

   --26
   select *
   from Researcher r
   where EXISTS (
   select 1
   from Supervises
   where [SupervisorId] = r.Id
   )
   
   --27
SELECT
    p.Id,
    p.Title,
    (
        SELECT COUNT(*)
        FROM WorksOn w
        WHERE w.ProjectId = p.Id
    ) AS ResearcherCount
FROM ResearchProject p;
--28
select max(Budget) as SecondHighestBudget
from ResearchProject 
where Budget <(
select max(Budget)
from ResearchProject 
)

--29
SELECT Email AS [Contact Information]
FROM Researcher

UNION

SELECT [GrantName] AS [Contact Information]
FROM Grants;
--30
SELECT DISTINCT r.Id, r.FirstName, r.LastName
FROM Researcher r
INNER JOIN WorksOn w
    ON r.Id = w.ResearcherId
WHERE NOT EXISTS (
    SELECT 1
    FROM Publication rp
    WHERE rp.Id = r.Id
);
--31
SELECT DISTINCT r.Id, r.FirstName
FROM Researcher r 
where r.id in (
select SupervisorId
from Supervises 
    WHERE SupervisorId IS NOT NULL

)
and r.id in(
select DISTINCT LeaderId 
from ResearchProject 

)

--32
WITH TotalHours AS (
    SELECT 
        ResearcherId, 
        SUM(HoursPerWeek) AS TotalHoursPerWeek
    FROM WorksOn
    GROUP BY ResearcherId
)
SELECT r.Id, r.FirstName, r.LastName, t.TotalHoursPerWeek
FROM TotalHours t
JOIN Researcher r ON r.Id = t.ResearcherId
WHERE t.TotalHoursPerWeek > 40;
--33
WITH BudgetCTE AS (
    SELECT LeaderId AS ResearcherId, SUM(Budget) AS TotalBudget
    FROM ResearchProject
    GROUP BY LeaderId
),
PubCTE AS (
    SELECT Id, COUNT(*) AS PublicationCount
    FROM Publication
    GROUP BY Id
)
SELECT r.Id, r.FirstName, r.LastName, b.TotalBudget, p.PublicationCount
FROM BudgetCTE b
JOIN PubCTE p ON b.ResearcherId = p.Id
JOIN Researcher r ON r.Id = b.ResearcherId
WHERE b.TotalBudget > 100000 AND p.PublicationCount >= 3;
--34
GO
CREATE FUNCTION dbo.ProjectDaysActive (@ProjectId INT)
RETURNS INT
AS
BEGIN
    DECLARE @Days INT;

    SELECT @Days = DATEDIFF(DAY, StartDate, ISNULL(EndDate, GETDATE()))
    FROM ResearchProject
    WHERE Id = @ProjectId;

    RETURN @Days;
END;
GO
--35

 create function dbo.ResearcherProjects(@ResearcherId int )
 returns table
 as 
 return(
  SELECT p.Title, w.Role, w.HoursPerWeek
    FROM WorksOn w
    JOIN ResearchProject p ON p.Id = w.ProjectId
    WHERE w.ResearcherId = @ResearcherId
 )

 --36
 go
CREATE FUNCTION dbo.ResearcherStats(@ResearcherId INT)
RETURNS @Stats TABLE (
    TotalProjects INT,
    TotalPublications INT,
    TotalHours INT,
    AvgCitations DECIMAL(10,2)
)
AS
BEGIN
    INSERT INTO @Stats
    SELECT
        (SELECT COUNT(*) FROM WorksOn WHERE ResearcherId = @ResearcherId),
        (SELECT COUNT(*) FROM Publication WHERE Id = @ResearcherId),
        (SELECT SUM(HoursPerWeek) FROM WorksOn WHERE ResearcherId = @ResearcherId),
        (SELECT AVG(CitationCount) FROM Publication WHERE id = @ResearcherId);
    RETURN;
END;
--37
CREATE NONCLUSTERED INDEX IX_ResearchProject_Status_StartDate
ON ResearchProject(Status, StartDate);
--38
--Clustered Index: A clustered index defines the physical order of rows in the table
--The table data itself is stored in the order of the clustered index.
--Because a table can only be stored in one physical order, a table can have only ONE clustered index.
--Non-Clustered Index:
--non-clustered index is a separate structure from the table data
--It contains the indexed column(s) and a pointer to the actual row in the table
--39
CREATE NONCLUSTERED INDEX IX_Researcher_Email_Covering
ON Researcher (Email)
INCLUDE (FirstName, LastName);
--coveringIndex: an index contain all columns needed to satisfy a query
--why : Faster reads: SQL Server can answer the query using only the index
--Fewer I/O operations: No need to go back to the table (no bookmark/key lookup)

--40
go
 create or alter view ActiveProjectSummary as
 select  Title as ProjectTitle ,
 r.FirstName + '' +LastName as resercherLeader ,
 COUNT(*) as countMember ,
 SUM(Budget) as totalBudget
 from ResearchProject rp  inner join Researcher r on
rp.LeaderId =r.Id
 left join WorksOn w
 on rp.Id=w.ProjectId
 WHERE rp.Status = 'Active'
GROUP BY 
    rp.Title,
    r.FirstName,
    r.LastName,
    rp.Budget;
GO


--41
CREATE VIEW dbo.ResearcherPublicationStats
WITH SCHEMABINDING
AS
SELECT
    r.Id AS ResearcherId,
    r.FirstName + ' ' + r.LastName AS FullName,
    COUNT_BIG(pu.PublicationId) AS TotalPublications
FROM dbo.Researcher r
LEFT JOIN dbo.Publishes pu
    ON r.Id = pu.ResearcherId
GROUP BY
    r.Id,
    r.FirstName,
    r.LastName;
GO

       
       CREATE UNIQUE CLUSTERED INDEX IX_ResearcherPublicationStats
ON dbo.ResearcherPublicationStats (ResearcherId);
GO

--42
---requirements and restrictions:
   --- with schemabinding,dbo + viewname ,count_big , not use outer jouin and *  

   --- performance benefits?: store data in hard desk ,sql use view automatic 
   --- When would you choose an indexed view over a regular view or a table? : 
   --when use aggregation ,  reapet query and donot use indexd view when data echanged
    


    --43
    CREATE PROCEDURE dbo.AddResearcherToProject
    @ResearcherId INT,
    @ProjectId INT,
    @JoinDate DATE,
    @Role NVARCHAR(100),
    @HoursPerWeek INT
AS
begin 

set nocount on ;
IF NOT EXISTS (SELECT 1 FROM Researcher WHERE Id = @ResearcherId)
        RETURN -1;
         IF NOT EXISTS (SELECT 1 FROM ResearchProject WHERE Id = @ProjectId)
        RETURN -1;
          IF EXISTS (
        SELECT 1 
        FROM WorksOn 
        WHERE ResearcherId = @ResearcherId 
          AND ProjectId = @ProjectId
    )
        RETURN -1;
            INSERT INTO WorksOn (ResearcherId, ProjectId, JoinDate, Role, HoursPerWeek)
    VALUES (@ResearcherId, @ProjectId, @JoinDate, @Role, @HoursPerWeek);

    RETURN 0;
end

GO
--44
CREATE PROCEDURE dbo.UpdateProjectStatus
    @ProjectId INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM ResearchProject WHERE Id = @ProjectId)
            THROW 50001, 'Project does not exist', 1;

        IF NOT EXISTS (SELECT 1 FROM WorksOn WHERE ProjectId = @ProjectId)
            THROW 50002, 'Project has no researchers assigned', 1;

        IF NOT EXISTS (SELECT 1 FROM Grants WHERE Id = @ProjectId)
            THROW 50003, 'Project has no funding source', 1;

        UPDATE ResearchProject
        SET Status = 'Active'
        WHERE Id = @ProjectId
          AND Status = 'Pending';
    END TRY
    BEGIN CATCH
        PRINT ERROR_MESSAGE();
        RETURN -1;
    END CATCH

    RETURN 0;
END;
GO


--45
create procedure   dbo.GetResearcherStats 
@resercherId int,
@totalProjects int output,
    @TotalPublications INT OUTPUT,
    @TotalWeeklyHours INT OUTPUT



as
begin 

    SET NOCOUNT ON;
select @totalProjects =count(*)
from WorksOn
where ResearcherId=@resercherId
 
 select     @TotalPublications= count(*)
 from Publication 
 where Id=@resercherId 
 SELECT @TotalWeeklyHours = ISNULL(SUM(HoursPerWeek), 0)
    FROM WorksOn
    WHERE ResearcherId = @resercherId;
end
go
--46
CREATE TRIGGER trg_LimitResearcherProjects
ON dbo.WorksOn
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.WorksOn w
            ON i.ResearcherId = w.ResearcherId
        GROUP BY i.ResearcherId
        HAVING COUNT(*) > 5
    )
    BEGIN
        RAISERROR ('A researcher cannot be assigned to more than 5 projects.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO


--47
CREATE TRIGGER trg_UpdateProjectStatus
ON dbo.ResearchProject
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE rp
    SET Status = 'Completed'
    FROM dbo.ResearchProject rp
    JOIN inserted i
        ON rp.Id = i.Id
    WHERE i.EndDate IS NOT NULL
      AND i.EndDate < GETDATE();
END;
GO
 --48
 CREATE TABLE dbo.GrantsAudit (
    AuditId INT IDENTITY(1,1) PRIMARY KEY,
    GrantId INT,
    OldAmount DECIMAL(18,2),
    NewAmount DECIMAL(18,2),
    ModifiedBy SYSNAME,
    ModifiedDate DATETIME
);
GO
CREATE TRIGGER trg_Grants_Audit
ON dbo.Grants
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.GrantsAudit (GrantId, OldAmount, NewAmount, ModifiedBy, ModifiedDate)
    SELECT
        d.Id,
        d.Amount,
        i.Amount,
        SYSTEM_USER,
        GETDATE()
    FROM deleted d
    JOIN inserted i
        ON d.Id = i.Id;
END;
GO
  --49
  BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.ResearchProject (Title, StartDate, Budget, Status, LeaderId)
    VALUES ('New AI Project', GETDATE(), 100000, 'Pending', 1);

    DECLARE @NewProjectId INT = SCOPE_IDENTITY();

    INSERT INTO dbo.WorksOn (ResearcherId, ProjectId, JoinDate, Role, HoursPerWeek)
    VALUES (1, @NewProjectId, GETDATE(), 'Leader', 20);

    INSERT INTO dbo.Grants (Id, Amount, StartDate)
    VALUES (@NewProjectId, 100000, GETDATE());

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    ROLLBACK TRANSACTION;
    RAISERROR ('Transaction failed. All changes were rolled back.', 16, 1);
END CATCH;
GO
--50
--ACID Properties of Transactions:
--1 Atomicity :
--A transaction is an all-or-nothing operation. Either all its steps succeed, or none of them are applied
--Example (University Research DB):
--WHEN you create new project 
--innsert the project
--Assign the leader
--Allocate a grant
--If allocating the grant fails, the whole transaction is rolled back, so the project and assignment are not saved either

--2 Consistency:
---A transaction must take the database from one valid state to another valid state, respecting all rules, constraints, and relationships
--Example:
--A project should not become Active unless it has:
--At least one researcher assigned
--At least one funding source
--The transaction ensures these rules are not viola
 

 --3 Isolation:
 --Each transaction runs as if it is the only one in the system. Concurrent transactions do not interfere with each other
 --Example:
--Two users updating different projects at the same time should not see or affect each other’s partial changes. Each transaction works independently until it is committed.

--Durability:
--Once a transaction is committed, its changes are permanently saved, even if the system crashes afterward
--Example:
--After committing a new research project, it will remain in the database even if the server shuts down or restarts


--51
--1 
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::dbo TO ResearchManager;
--2
GRANT SELECT, INSERT ON dbo.Researcher TO ResearchAssistant;
GRANT SELECT, INSERT ON dbo.Publication TO ResearchAssistant;
--3
GRANT SELECT ON SCHEMA::dbo TO DataAnalyst;
DENY SELECT ON dbo.Researcher TO DataAnalyst;
DENY SELECT ON dbo.Publication TO DataAnalyst;
DENY SELECT ON dbo.ResearchProject TO DataAnalyst;
 

 --52
 REVOKE INSERT, UPDATE ON dbo.Researcher FROM ResearchAssistant;
--Difference between GRANT, REVOKE, and DENY
--Grant : allow permission to user 
--Revoke:Removes a previously granted permission.
--Deny:Explicitly blocks a permission.
--53
 -- 1 query A ,b
 -- THE BETTER IS Query B 
 --why ?
 -- EXISTS stops searching as soon as it finds the first matching row.
--IN may need to build and scan the full subquery result set first.

--54
SELECT p.Title, r.FirstName, r.LastName
FROM ResearchProject p LEFT JOIN WorksOn w
ON p.Id = w.ProjectId
LEFT JOIN Researcher r
ON w.ResearcherId = r.Id
WHERE p.Status = 'Active'
ORDER BY p.StartDate DESC
-- 1 Add appropriate indexes
-- 2 Change LEFT JOIN to INNER JOIN  This reduces result size and improves join performance
--3  use a derived table or CTE  

-- 55
--Option A:
SELECT TOP 10 p.Title, r.FirstName, r.LastName, p.CitationCount
FROM Publication p
JOIN Researcher r ON p.Id = r.Id
ORDER BY p.CitationCount DESC;
--pros: always retrive data ,simple
--cons:Repetitive coding ? higher chance of errors,Harder to maintain if query logic changes
--option B 
go
 CREATE VIEW vw_TopCitedPublications AS
SELECT TOP 10 p.Title, r.FirstName, r.LastName, p.CitationCount
FROM Publication p
JOIN Researcher r ON p.id = r.Id
ORDER BY p.CitationCount DESC; 

--pros:Reusable ? query users can just SELECT * FROM vw_TopCitedPublications
--cons:Regular view does not improve performance much,Reusable ? query users can just SELECT * FROM vw_TopCitedPublications

--option C :
go
CREATE PROCEDURE sp_GetTopCitedPublications
AS
BEGIN
    SELECT TOP 10 p.Title, r.FirstName, r.LastName, p.CitationCount
    FROM Publication p
    JOIN Researcher r ON p.id = r.Id
    ORDER BY p.CitationCount DESC;
END;
 --pros:Reusable ? call with EXEC sp_GetTopCitedPublications,Encapsulates logic easier maintenance
 --cons:Data still calculated at runtime may be slow on very large tables
 

 --option D:
 GO
 CREATE VIEW vw_TopCitedPublication
WITH SCHEMABINDING
AS
SELECT p.Id, p.Id, p.Title, p.CitationCount
FROM dbo.Publication p;
GO

CREATE UNIQUE CLUSTERED INDEX IX_vw_TopCited ON vw_TopCitedPublication(Id);

-- PROS:Performance much faster, because results are materialized on disk,precomputed results
--CONS:More complex to maintain,Insert,Updat,Delete on Publications table is slower indexed view updates automatically.
