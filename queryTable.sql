
---------- Query 1 ----------

SELECT
    road.RoadID,  
    road.RoadName,  
    road.RoadDescription,  
    road.RoadLength,  
    cat.CategoryType 
FROM "Road" road, "Road Category" cat 
WHERE UPPER(cat.CategoryType) = UPPER('&category') 
AND road.RoadCategory = cat.CategoryID 
ORDER BY road.RoadLength DESC;

---------- Query 2 ----------

SELECT
    projroad.RoadID,
    projroad.ProjectCode,
    road.RoadName,
    proj.ProjectName,  
    proj.ProjectDateStart,
    proj.ProjectDateEnd
FROM "Road" road, "Project" proj, "Project Road" projroad
WHERE UPPER(road.RoadName) = UPPER('&roadName')
AND road.RoadID = projroad.RoadID
AND proj.ProjectCode = projroad.ProjectCode
ORDER BY proj.ProjectDateStart DESC;

---------- Query 3 ----------

SELECT
    hist.ProjectCode,
    staff.FirstName || ' ' || staff.LastName AS EmployeeName,
    role.RoleName, 
    NVL(hist.EmployeeRoleDateStart, '31-DEC-50'),
    hist.EmployeeRoleDateEnd
FROM "Staff" staff, "Role" role, "Role History" hist
WHERE UPPER(hist.ProjectCode) = UPPER('&code')
AND (
    hist.EmployeeRoleDateEnd > SYSDATE
    OR hist.EmployeeRoleDateEnd IS NULL
)
AND staff.EmployeeID = hist.EmployeeID
AND role.RoleID = hist.roleID
ORDER BY hist.EmployeeRoleDateStart;

---------- Query 4 ----------

SELECT
    ProjectCode,
    COUNT(ContractNumber)   AS Contracts,
    SUM(EstimatedCost)      AS EstimatedCostTotal,
    SUM(ActualCost)         AS ActualCostTotal,
    AVG(EstimatedCost)      AS EstimatedCostAverage,
    AVG(ActualCost)         AS ActualCostAverage
FROM
    "Contract"
GROUP BY ProjectCode
ORDER BY ActualCostTotal DESC NULLS LAST;

---------- Query 5 ----------

SELECT
    road.RoadID,
    road.RoadName,
    proj.ProjectCode,
    proj.ProjectName,
    com.ContractorName
FROM
    "Road"                  road,
    "Project"               proj,
    "Contractor Company"    com,
    "Contract"              con,
    "Project Road"          projroad
WHERE UPPER(con.ContractorID) = UPPER('&name')
AND con.ContractorID = com.ContractorID
AND proj.ProjectCode = con.ProjectCode
AND proj.ProjectCode = projroad.ProjectCode
AND road.RoadID = projroad.RoadID;