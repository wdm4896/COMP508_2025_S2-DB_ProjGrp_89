
------------------------- DROP EXISTING TABLES -------------------------

DROP TABLE "Location" CASCADE CONSTRAINTS;
DROP TABLE "Road Category" CASCADE CONSTRAINTS;
DROP TABLE "Road" CASCADE CONSTRAINTS;
DROP TABLE "Project" CASCADE CONSTRAINTS;
DROP TABLE "Project Road" CASCADE CONSTRAINTS;
DROP TABLE "Staff" CASCADE CONSTRAINTS;
DROP TABLE "Project Staff" CASCADE CONSTRAINTS;
DROP TABLE "Role" CASCADE CONSTRAINTS;
DROP TABLE "Role History" CASCADE CONSTRAINTS;
DROP TABLE "Contractor Company" CASCADE CONSTRAINTS;
DROP TABLE "Contract" CASCADE CONSTRAINTS;

------------------------- CREATE TABLES -------------------------

-------------------- Location --------------------

CREATE TABLE "Location" ( 
    LocationID          NUMBER(4), 
    LocationName        VARCHAR2(100)   CONSTRAINT LocationName_nn NOT NULL, 
    Latitude            NUMBER(9, 6)    CONSTRAINT Latitude_nn NOT NULL, 
    Longitude           NUMBER(9, 6)    CONSTRAINT Longitude_nn NOT NULL, 
    LocationDescription VARCHAR2(255)
); 

ALTER TABLE "Location"
ADD (
    CONSTRAINT LocationID_pk
        PRIMARY KEY (LocationID),
        
    CONSTRAINT LocationID_ch
        CHECK (
            LocationID > 0
        ),
    
    CONSTRAINT Latitude_ch
        CHECK (
            Latitude >= -90
            AND Latitude <= 90
        ),
        
    CONSTRAINT Longitude_ch
        CHECK (
            Longitude >= -180
            AND Longitude <= 180
        )
);

-------------------- Road Category --------------------

CREATE TABLE "Road Category" (
    CategoryID      VARCHAR2(10),
    CategoryType    VARCHAR2(50)    CONSTRAINT CategoryType_nn NOT NULL
);

ALTER TABLE "Road Category" 
ADD (
    CONSTRAINT CategoryID_pk
        PRIMARY KEY (CategoryID),
        
    CONSTRAINT CategoryType_uk
        UNIQUE (CategoryType)
);

-------------------- Road --------------------

CREATE TABLE "Road" (
    RoadID          NUMBER(4), 
    RoadName        VARCHAR2(100)   CONSTRAINT RoadName_nn NOT NULL, 
    RoadDescription VARCHAR2(255), 
    RoadLength      NUMBER(10, 2)   CONSTRAINT RoadLength_nn NOT NULL, 
    RoadCategory    VARCHAR2(10)    CONSTRAINT RoadCategory_nn NOT NULL, 
    RoadStart       NUMBER(4)       CONSTRAINT RoadStart_nn NOT NULL, 
    RoadEnd         NUMBER(4)       CONSTRAINT RoadEnd_nn NOT NULL, 
    RoadParent      NUMBER(4)
); 

ALTER TABLE "Road"
ADD (
    CONSTRAINT RoadID_pk
        PRIMARY KEY (RoadID),
    
    CONSTRAINT RoadRoadCategory_fk
        FOREIGN KEY (RoadCategory)
        REFERENCES "Road Category" (CategoryID),
    
    CONSTRAINT RoadRoadStart_fk
        FOREIGN KEY (RoadStart)
        REFERENCES "Location" (LocationID), 
    
    CONSTRAINT RoadRoadEnd_fk 
        FOREIGN KEY (RoadEnd)
        REFERENCES "Location" (LocationID),
    
    CONSTRAINT RoadRoadParent_fk
        FOREIGN KEY (RoadParent)
        REFERENCES "Road" (RoadID),
        
    CONSTRAINT RoadID_ch
        CHECK (
            RoadID > 0
        ),

    CONSTRAINT RoadLength_ch
        CHECK (
            RoadLength > 0
        )
);

-------------------- Project --------------------

CREATE TABLE "Project" (
    ProjectCode         VARCHAR2(10),
    ProjectName         VARCHAR2(150)   CONSTRAINT ProjectName_nn NOT NULL,
    ProjectDescription  VARCHAR2(255),
    ProjectDateStart    DATE            CONSTRAINT ProjectDateStart_nn NOT NULL,
    ProjectDateEnd      DATE
);

ALTER TABLE "Project"
ADD (
    CONSTRAINT ProjectCode_pk
        PRIMARY KEY (ProjectCode),
    
    CONSTRAINT ProjectDateEnd_ch
        CHECK (
            ProjectDateEnd > ProjectDateStart
        )
)
MODIFY (
    ProjectDateStart DATE DEFAULT SYSDATE
);


-------------------- Project Road --------------------

CREATE TABLE "Project Road" (
    ProjectCode     VARCHAR(10),
    RoadID          NUMBER(4)
);

ALTER TABLE "Project Road"
ADD (
    CONSTRAINT ProjectCodeRoadID_pk
        PRIMARY KEY (ProjectCode, RoadID),
        
    CONSTRAINT ProjectRoadProjectCode_fk
        FOREIGN KEY (ProjectCode)
        REFERENCES "Project" (ProjectCode),
        
    CONSTRAINT ProjectRoadRoadID_fk
        FOREIGN KEY (RoadID)
        REFERENCES "Road" (RoadID)
);

-------------------- Staff --------------------

CREATE TABLE "Staff" (
    EmployeeID          VARCHAR2(8),
    FirstName           VARCHAR2(50)    CONSTRAINT FirstName_nn NOT NULL,
    LastName            VARCHAR2(50)    CONSTRAINT LastName_nn NOT NULL,
    DateOfBirth         DATE            CONSTRAINT DateOfBirth_nn NOT NULL,
    DateFirstEmployed   DATE            CONSTRAINT DateFirstEmployed_nn NOT NULL,
    Gender              VARCHAR2(20)    CONSTRAINT Gender_nn NOT NULL,
    PhoneNumber         VARCHAR2(20)    CONSTRAINT PhoneNumber_nn NOT NULL,
    EmailAddress        VARCHAR2(25)    CONSTRAINT EmailAddress_nn NOT NULL,
    PostalStreet        VARCHAR2(30)    CONSTRAINT PostalStreet_nn NOT NULL,
    PostalSuburb        VARCHAR2(25)    CONSTRAINT PostalSuburb_nn NOT NULL,
    PostalCity          VARCHAR2(30)    CONSTRAINT PostalCity_nn NOT NULL,
    PostalCode          VARCHAR2(4)     CONSTRAINT PostalCode_nn NOT NULL
);

ALTER TABLE "Staff"
ADD (
    CONSTRAINT EmployeeID_pk
        PRIMARY KEY (EmployeeID),
        
-- I would add a check to make sure an employee is 16 or older, but the idea
-- of a little kid being forced to work for AT is morbidly hilarious to me rn
-- and so I will not add such a check. - Daniel
        
    CONSTRAINT DateFirstEmployed_ch
        CHECK (
            DateFirstEmployed > DateOfBirth
        ),
        
    CONSTRAINT EmailAddress_uk 
        UNIQUE (EmailAddress)
)
MODIFY (
    DateFirstEmployed DATE DEFAULT SYSDATE
);

-------------------- Project Staff --------------------

CREATE TABLE "Project Staff" (
    ProjectCode     VARCHAR2(10),
    EmployeeID      VARCHAR2(8)
);

ALTER TABLE "Project Staff"
ADD (
    CONSTRAINT ProjectCodeEmployeeID_pk
        PRIMARY KEY (ProjectCode, EmployeeID),
    
    CONSTRAINT ProjectStaffProjectCode_fk
        FOREIGN KEY (ProjectCode)
        REFERENCES "Project" (ProjectCode),
    
    CONSTRAINT ProjectStaffEmployeeID_fk
        FOREIGN KEY (EmployeeID)
        REFERENCES "Staff" (EmployeeID)
);

-------------------- Role --------------------

CREATE TABLE "Role" (
    RoleID          VARCHAR2(10),
    RoleName        VARCHAR2(50)    CONSTRAINT RoleName_nn NOT NULL,
    RoleDescription VARCHAR2(255)
);

ALTER TABLE "Role"
ADD (
    CONSTRAINT RoleID_pk
        PRIMARY KEY (RoleID),

    CONSTRAINT RoleName_uk
        UNIQUE (RoleName)
);

-------------------- Role History --------------------

CREATE TABLE "Role History" (
    ProjectCode             VARCHAR2(10),
    EmployeeID              VARCHAR2(8),
    RoleID                  VARCHAR2(10),
    EmployeeRoleDateStart   DATE            CONSTRAINT EmployeeRoleDateStart_nn NOT NULL,
    EmployeeRoleDateEnd     DATE,
    ChangeReason            VARCHAR2(255)   CONSTRAINT ChangeReason NOT NULL
);

ALTER TABLE "Role History"
ADD (
    CONSTRAINT ProjectCodeEmployeeIDRoleID_pk
        PRIMARY KEY (RoleID, ProjectCode, EmployeeID),
    
    CONSTRAINT RoleHistoryProjectCodeEmployeeID_fk
        FOREIGN KEY (ProjectCode, EmployeeID)
        REFERENCES "Project Staff" (ProjectCode, EmployeeID),
        
    CONSTRAINT RoleHistoryRole_fk
        FOREIGN KEY (RoleID)
        REFERENCES "Role" (RoleID),
        
    CONSTRAINT EmployeeRoleEndDate_ch
        CHECK (
            EmployeeRoleDateEnd > EmployeeRoleDateStart
        )
)
MODIFY (
    ChangeReason VARCHAR2(255) DEFAULT 'Added to the project.'
);

-------------------- Contractor Company --------------------

CREATE TABLE "Contractor Company" (
    ContractorID        VARCHAR2(12),
    ContractorName      VARCHAR2(40),
    ContractorStreet    VARCHAR2(30)    CONSTRAINT ContractorStreet_nn NOT NULL,
    ContractorSuburb    VARCHAR2(25)    CONSTRAINT ContractorSuburb_nn NOT NULL,
    ContractorCity      VARCHAR2(30)    CONSTRAINT ContractorCity_nn NOT NULL,
    ContractorCode      VARCHAR2(4)     CONSTRAINT ContractorCode_nn NOT NULL,
    ContractorContact   VARCHAR2(30)    CONSTRAINT ContractorContact_nn NOT NULL
);

ALTER TABLE "Contractor Company"
ADD (
    CONSTRAINT ContractorID_pk
        PRIMARY KEY (ContractorID)
);

-------------------- Contract --------------------

CREATE TABLE "Contract" (
    ContractNumber      VARCHAR2(15),
    ContractName        VARCHAR2(100)   CONSTRAINT ContractName_nn NOT NULL,
    ContractDescription VARCHAR2(255),
    EstimatedCost       NUMBER(10, 2)   CONSTRAINT EstimatedCost_nn NOT NULL,
    ActualCost          NUMBER(10, 2),
    ContractDateStart   DATE            CONSTRAINT ContractDateStart_nn NOT NULL,
    ContractDateEnd     DATE,
    ProjectCode         VARCHAR2(10)    CONSTRAINT ProjectCode_nn NOT NULL,
    EmployeeID          VARCHAR2(8)     CONSTRAINT EmployeeID_nn NOT NULL,
    ContractorID        VARCHAR2(12)    CONSTRAINT ContractorID_nn NOT NULL
);

ALTER TABLE "Contract"
ADD (
    CONSTRAINT ContractNumber_pk
        PRIMARY KEY (ContractNumber),
        
    CONSTRAINT ContractProjectCodeEmployeeID_fk
        FOREIGN KEY (ProjectCode, EmployeeID)
        REFERENCES "Project Staff" (ProjectCode, EmployeeID),
        
    CONSTRAINT ContractContractorID_fk
        FOREIGN KEY (ContractorID)
        REFERENCES "Contractor Company" (ContractorID),
        
    CONSTRAINT EstimatedCost_ch
        CHECK (
            EstimatedCost >= 0
        ),
    
    CONSTRAINT ActualCost_ch
        CHECK (
            ActualCost >= 0
        ),
    
    CONSTRAINT ContractDateEnd_ch
        CHECK (
            ContractDateEnd > ContractDateStart
        )
);

------------------------- POPULATING TABLE DATA -------------------------

-------------------- Location --------------------

INSERT INTO "Location" VALUES (
    1000,
    'Hibiscus Coast',
    -36.6058,
    174.6978,
    'The Hibiscus Coast is a populated area on a stretch of the Hauraki Gulf coast in New Zealand''s Auckland Region.'
);

INSERT INTO "Location" VALUES (
    1100,
    'Pukekohe',
    -37.12,
    174.54,
    'Pukekohe is a town in the Auckland Region of the North Island of New Zealand.'
);

INSERT INTO "Location" VALUES (
    1200,
    'Waiuku',
    -37.249,
    174.730,
    'Waiuku is a rural town in the Auckland Region of New Zealand.'
);

INSERT INTO "Location" VALUES (
    1300,
    'Warkworth',
    -36.24,
    174.40,
    'Warkworth is a town on the Northland Peninsula in the upper North Island of New Zealand.'
);

INSERT INTO "Location" VALUES (
    1400,
    'Riverhead',
    -36.758,
    174.592,
    'Riverhead is a small, historically predominantly working-class town located at the head of the Waitematā Harbour in the north-west of Auckland, New Zealand.'
);

INSERT INTO "Location" VALUES (
    1500,
    'Helensville',
    -36.4047,
    174.2658,
    'Helensville is a town in the North Island of New Zealand.'
);

INSERT INTO "Location" VALUES (
    1600,
    'Maraetai',
    -36.881,
    175.042,
    'Maraetai is a coastal town to the east of Auckland in New Zealand, on the Pōhutukawa Coast.'
);

INSERT INTO "Location" VALUES (
    1700,
    'Wellsford',
    -36.1745,
    174.3124,
    'Wellsford is a town on the Northland Peninsula in the northern North Island of New Zealand.'
);

INSERT INTO "Location" VALUES (
    1800,
    'Waimauku',
    -36.467,
    174.2936,
    'Waimauku is a small locality in the Auckland Region of New Zealand.'
);

INSERT INTO "Location" VALUES (
    1900,
    'Parakai',
    -36.660441,
    174.432660,
    'Parakai is a town in the North Island of New Zealand, sited 43 kilometres (27 miles) northwest of Auckland, close to the southern extremity of the Kaipara Harbour.'
);

-------------------- Road Category --------------------

INSERT INTO "Road Category" VALUES (
    'LOC_ST',
    'Local street'
);

INSERT INTO "Road Category" VALUES (
    'URB_CON',
    'Urban connector'
);

INSERT INTO "Road Category" VALUES (
    'ACT_ST',
    'Activity street'
);

INSERT INTO "Road Category" VALUES (
    'CIV_SPC',
    'Civic space'
);

INSERT INTO "Road Category" VALUES (
    'MAIN_ST',
    'Main street'
);

INSERT INTO "Road Category" VALUES (
    'CTY_HUB',
    'City hub'
);

INSERT INTO "Road Category" VALUES (
    'TRNS_COR',
    'Transit corridor'
);

INSERT INTO "Road Category" VALUES (
    'RUR_RD',
    'Rural road'
);

INSERT INTO "Road Category" VALUES (
    'RUR_CON',
    'Rural connector'
);

INSERT INTO "Road Category" VALUES (
    'PU_RD',
    'Peri-urban road'
);

INSERT INTO "Road Category" VALUES (
    'STOP_PL',
    'Stopping place'
);

INSERT INTO "Road Category" VALUES (
    'INTR_CON',
    'Interregional connector'
);

-------------------- Road --------------------

INSERT INTO "Road" VALUES (
    1000,
    'Great North Road',
    DEFAULT,
    115.78,
    'INTR_CON',
    1000,
    1300,
    NULL
);

INSERT INTO "Road" VALUES (
    1100,
    'Lincoln Road',
    DEFAULT,
    56.38,
    'LOC_ST',
    1000,
    1100,
    1000
);

INSERT INTO "Road" VALUES (
    1200,
    'Railside Avenue',
    DEFAULT,
    23.81,
    'ACT_ST',
    1200,
    1300,
    1000
);

INSERT INTO "Road" VALUES (
    2000,
    'Westgate Drive',
    DEFAULT,
    37.98,
    'RUR_RD',
    1700,
    1700,
    NULL
);

INSERT INTO "Road" VALUES (
    3000,
    'Main Road',
    DEFAULT,
    106.26,
    'MAIN_ST',
    1200,
    1600,
    NULL
);

INSERT INTO "Road" VALUES (
    3100,
    'East Coast Road',
    DEFAULT,
    25.89,
    'URB_CON',
    1300,
    1400,
    3000
);

INSERT INTO "Road" VALUES (
    3200,
    'Lake Road',
    DEFAULT,
    56.13,
    'LOC_ST',
    1500,
    1600,
    3000
);

INSERT INTO "Road" VALUES (
    3210,
    'Riversdale Road',
    DEFAULT,
    15.62,
    'STOP_PL',
    1500,
    1500,
    3200
);

INSERT INTO "Road" VALUES (
    4000,
    'West Tamaki Road',
    DEFAULT,
    34.64,
    'CIV_SPC',
    1800,
    1800,
    NULL
);

INSERT INTO "Road" VALUES (
    5000,
    'Great South Road',
    DEFAULT,
    114.33,
    'INTR_CON',
    1500,
    1900,
    NULL
);

INSERT INTO "Road" VALUES (
    5100,
    'Titirangi Road',
    DEFAULT,
    67.29,
    'URB_CON',
    1600,
    1800,
    5000
);

INSERT INTO "Road" VALUES (
    5110,
    'Swanson Road',
    DEFAULT,
    18.76,
    'TRNS_COR',
    1600,
    1700,
    5100
);

INSERT INTO "Road" VALUES (
    6000,
    'Albany Highway',
    DEFAULT,
    86.34,
    'URB_CON',
    1700,
    1900,
    NULL
);

INSERT INTO "Road" VALUES (
    6100,
    'Massey Road',
    DEFAULT,
    25.98,
    'ACT_ST',
    1700,
    1800,
    6000
);

INSERT INTO "Road" VALUES (
    6200,
    'Beach Road',
    DEFAULT,
    19.84,
    'LOC_ST',
    1800,
    1900,
    6000
);

-------------------- Project --------------------

INSERT INTO "Project" VALUES (
    'IMP210358',
    'Improving safety and visibility at the Lake Road and East Coast Road intersection',
    'We’re responding to safety concerns raised by the community by making improvements to safety and visibility for motorists when travelling through the intersection of Lake Road and East Coast Road.',
    '01-FEB-21',
    '01-JUL-21'
);

INSERT INTO "Project" VALUES (
    'NEW220970',
    'New and improved bus services for Parakai',
    'AT is providing public transport that goes to more places more often, including areas where there is population growth and new housing.',
    '09-MAY-22',
    '27-OCT-22'
);

INSERT INTO "Project" VALUES (
    'IMP230860',
    'Making it safer to cross West Tamaki Road in Waimauku',
    'We are planning safety improvements to the intersection of West Tamaki Road, Weston Avenue and Oakland Avenue.',
    '15-AUG-23',
    '12-JAN-24'
);

INSERT INTO "Project" VALUES (
    'IMP241546',
    'Improving road safety along Titirangi Road in Maraetai',
    'As part our road safety programme, we will be making Titirangi Road safer for all vehicles travelling through the area.',
    '10-SEP-24',
    '24-APR-25'
);

INSERT INTO "Project" VALUES (
    'IMP251241',
    'Improving safety and visibility at the walkway to Orewa Primary School',
    'We''re responding to requests from the community to make the walkway for families walking to and from Orewa Primary School.',
    '21-JUL-25',
    '12-DEC-25'
);

INSERT INTO "Project" VALUES (
    'IMP250479',
    'Improving Vehicle Access and Traffic Flow on Massey Road',
    'We''re making changes to Massey Road to improve vehicle access and traffic flow.',
    DEFAULT,
    DEFAULT
);

INSERT INTO "Project" VALUES (
    'IMP270205',
    'Improving pedestrian safety and visibility outside Papatoetoe North School on Railside Avenue',
    'We’re making changes to improve pedestrian safety on Railside Avenue, in response to community concerns and poor driver behaviour.',
    '15-FEB-27',
    DEFAULT
);

-------------------- Project Road --------------------

INSERT INTO "Project Road" VALUES (
    'IMP210358',
    3200
);

INSERT INTO "Project Road" VALUES (
    'NEW220970',
    6200
);

INSERT INTO "Project Road" VALUES (
    'IMP230860',
    4000
);

INSERT INTO "Project Road" VALUES (
    'IMP241546',
    5100
);

INSERT INTO "Project Road" VALUES (
    'IMP251241',
    1100
);

INSERT INTO "Project Road" VALUES (
    'IMP250479',
    6100
);

INSERT INTO "Project Road" VALUES (
    'IMP270205',
    1200
);

-------------------- Staff --------------------

INSERT INTO "Staff" VALUES (
    'AT190435',
    'Lettie',
    'Ryland',
    '01-JUN-85',
    '14-AUG-19',
    'Woman',
    '+64 21239487',
    'lryland',
    '4 Lowell Place',
    'Massey',
    'Waitakere',
    '3112'
);

INSERT INTO "Staff" VALUES (
    'AT220047',
    'Shelton',
    'Dalton',
    '17-FEB-99',
    '09-FEB-22',
    'Man',
    '+64 21405857',
    'sdaldon',
    '4 Mitchell Road',
    'Surfdale',
    'Waiheke Island',
    '5036'
);

INSERT INTO "Staff" VALUES (
    'AT130257',
    'Bob',
    'Hodges',
    '22-JUL-1977',
    '20-MAY-2013',
    'Man',
    '+64 27583188',
    'bhodges',
    '38 Northboro Road',
    'Hauraki',
    'North Shore',
    '1052'
);

INSERT INTO "Staff" VALUES (
    'AT170387',
    'Brendon',
    'Hermanson',
    '04-MAR-92',
    '05-SEP-17',
    'Man',
    '+64 224339123',
    'bhermanson',
    '46C Beresford Street Central',
    'Freemans Bay',
    'Auckland',
    '9400'
);

INSERT INTO "Staff" VALUES (
    'AT230038',
    'Annis',
    'Hepburn',
    '02-FEB-02',
    '28-MAR-23',
    'Genderfluid',
    '+64 26242762',
    'ahepburn',
    '6 Brunswick Rise',
    'Mangere',
    'Manukau',
    '0626'
);

INSERT INTO "Staff" VALUES (
    'AT240126',
    'Aubrey',
    'Nightingale',
    '07-OCT-04',
    '26-APR-24',
    'Non-Binary',
    '+64 21845517',
    'anightingale',
    '174 Titirangi Road',
    'New Lynn',
    'Waitakere',
    '2016'
);

INSERT INTO "Staff" VALUES (
    'AT230528',
    'Chrystal',
    'Turnbull',
    '31-OCT-95',
    '06-SEP-23',
    'Woman',
    '+64 2271277337',
    'cturnbull',
    '25 Meadows Drive',
    'Clevedon',
    'Manukau',
    '1022'
);

INSERT INTO "Staff" VALUES (
    'AT160122',
    'Rowland',
    'Gardiner',
    '07-FEB-82',
    '11-APR-16',
    'Man',
    '+64 27552813',
    'rgardiner',
    '83B Hobsonville Point Road',
    'Hobsonville',
    'Waitakere',
    '0626'
);

INSERT INTO "Staff" VALUES (
    'AT250116',
    'Casey',
    'Pearson',
    '12-NOV-03',
    '17-APR-25',
    'Non-Binary',
    '+64 269263320',
    'cpearson',
    '9 Mark Williams Place',
    'Clevedon',
    'Manukau',
    '2104'
);

INSERT INTO "Staff" VALUES (
    'AT241098',
    'Darcy',
    'Beverly',
    '09-DEC-01',
    '11-NOV-24',
    'Woman',
    '+64 21960769',
    'dbeverly',
    '14 Suffolk Down Road',
    'Karaka',
    'Franklin',
    '6035'
);

-------------------- Project Staff --------------------

--------------- IMP210358 ---------------

INSERT INTO "Project Staff" VALUES (
    'IMP210358',
    'AT190435'
);

INSERT INTO "Project Staff" VALUES (
    'IMP210358',
    'AT130257'
);

INSERT INTO "Project Staff" VALUES (
    'IMP210358',
    'AT170387'
);

INSERT INTO "Project Staff" VALUES (
    'IMP210358',
    'AT160122'
);

--------------- NEW220970 ---------------

INSERT INTO "Project Staff" VALUES (
    'NEW220970',
    'AT160122'
);

INSERT INTO "Project Staff" VALUES (
    'NEW220970',
    'AT220047'
);

INSERT INTO "Project Staff" VALUES (
    'NEW220970',
    'AT190435'
);

INSERT INTO "Project Staff" VALUES (
    'NEW220970',
    'AT130257'
);

--------------- IMP230860 ---------------

INSERT INTO "Project Staff" VALUES (
    'IMP230860',
    'AT170387'
);

INSERT INTO "Project Staff" VALUES (
    'IMP230860',
    'AT220047'
);

INSERT INTO "Project Staff" VALUES (
    'IMP230860',
    'AT160122'
);

INSERT INTO "Project Staff" VALUES (
    'IMP230860',
    'AT230038'
);

INSERT INTO "Project Staff" VALUES (
    'IMP230860',
    'AT230528'
);

--------------- IMP241546 ---------------

INSERT INTO "Project Staff" VALUES (
    'IMP241546',
    'AT240126'
);

INSERT INTO "Project Staff" VALUES (
    'IMP241546',
    'AT170387'
);

INSERT INTO "Project Staff" VALUES (
    'IMP241546',
    'AT220047'
);

INSERT INTO "Project Staff" VALUES (
    'IMP241546',
    'AT160122'
);

INSERT INTO "Project Staff" VALUES (
    'IMP241546',
    'AT241098'
);

INSERT INTO "Project Staff" VALUES (
    'IMP241546',
    'AT130257'
);

--------------- IMP251241 ---------------

INSERT INTO "Project Staff" VALUES (
    'IMP251241',
    'AT130257'
);

INSERT INTO "Project Staff" VALUES (
    'IMP251241',
    'AT240126'
);

INSERT INTO "Project Staff" VALUES (
    'IMP251241',
    'AT250116'
);

INSERT INTO "Project Staff" VALUES (
    'IMP251241',
    'AT160122'
);

INSERT INTO "Project Staff" VALUES (
    'IMP251241',
    'AT241098'
);

--------------- IMP250479 ---------------

INSERT INTO "Project Staff" VALUES (
    'IMP250479',
    'AT190435'
);

INSERT INTO "Project Staff" VALUES (
    'IMP250479',
    'AT240126'
);

INSERT INTO "Project Staff" VALUES (
    'IMP250479',
    'AT250116'
);

INSERT INTO "Project Staff" VALUES (
    'IMP250479',
    'AT230528'
);

--------------- IMP270205 ---------------

INSERT INTO "Project Staff" VALUES (
    'IMP270205',
    'AT230038'
);

INSERT INTO "Project Staff" VALUES (
    'IMP270205',
    'AT240126'
);

INSERT INTO "Project Staff" VALUES (
    'IMP270205',
    'AT190435'
);

INSERT INTO "Project Staff" VALUES (
    'IMP270205',
    'AT130257'
);

-------------------- Role --------------------

INSERT INTO "Role" VALUES (
    'CON_MAN',
    'Contract Manager',
    DEFAULT
);

INSERT INTO "Role" VALUES (
    'RA_MAN',
    'Risk and Assurance Manager',
    DEFAULT
);

INSERT INTO "Role" VALUES (
    'PROJ_MAN',
    'Project Manager',
    DEFAULT
);

INSERT INTO "Role" VALUES (
    'INF_ENG',
    'Infrastructure Engineer',
    DEFAULT
);

INSERT INTO "Role" VALUES (
    'PLAN_SP',
    'Planning Specialist',
    DEFAULT
);

INSERT INTO "Role" VALUES (
    'ACC',
    'Accountant',
    DEFAULT
);

INSERT INTO "Role" VALUES (
    'DAT_ANAL',
    'Data Analyst',
    DEFAULT
);

INSERT INTO "Role" VALUES (
    'URB_DES',
    'Urban Designer',
    DEFAULT
);

INSERT INTO "Role" VALUES (
    'IT_SPEC',
    'Information Technology Specialist',
    DEFAULT
);

INSERT INTO "Role" VALUES (
    'CONS_WOR',
    'Construction Worker',
    DEFAULT
);

-------------------- Role History --------------------

--------------- IMP210358 ---------------

INSERT INTO "Role History" VALUES (
    'IMP210358',
    'AT190435',
    'CON_MAN',
    '01-FEB-21',
    '01-JUL-21',
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'IMP210358',
    'AT130257',
    'URB_DES',
    '01-FEB-21',
    '01-JUL-21',
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'IMP210358',
    'AT170387',
    'PROJ_MAN',
    '01-FEB-21',
    '01-JUL-21',
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'IMP210358',
    'AT160122',
    'IT_SPEC',
    '01-FEB-21',
    '01-JUL-21',
    DEFAULT
);

--------------- NEW220970 ---------------

INSERT INTO "Role History" VALUES (
    'NEW220970',
    'AT160122',
    'CON_MAN',
    '09-MAY-22',
    '27-OCT-22',
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'NEW220970',
    'AT220047',
    'INF_ENG',
    '09-MAY-22',
    '27-OCT-22',
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'NEW220970',
    'AT190435',
    'PLAN_SP',
    '09-MAY-22',
    '27-OCT-22',
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'NEW220970',
    'AT130257',
    'CONS_WOR',
    '09-MAY-22',
    '27-OCT-22',
    DEFAULT
);

--------------- IMP230860 ---------------

INSERT INTO "Role History" VALUES (
    'IMP230860',
    'AT170387',
    'CON_MAN',
    '15-AUG-23',
    '12-JAN-24',
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'IMP230860',
    'AT220047',
    'ACC',
    '15-AUG-23',
    '12-JAN-24',
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'IMP230860',
    'AT160122',
    'DAT_ANAL',
    '15-AUG-23',
    '30-AUG-23',
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'IMP230860',
    'AT230038',
    'IT_SPEC',
    '15-AUG-23',
    '12-JAN-24',
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'IMP230860',
    'AT230528',
    'DAT_ANAL',
    '06-SEP-23',
    '12-JAN-24',
    'Replacement for the previous data analyst who is temporarily absent due to medical issues.'
);

--------------- IMP241546 ---------------

INSERT INTO "Role History" VALUES (
    'IMP241546',
    'AT240126',
    'CON_MAN',
    '10-SEP-24',
    '24-APR-25',
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'IMP241546',
    'AT170387',
    'ACC',
    '10-SEP-24',
    '24-APR-25',
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'IMP241546',
    'AT220047',
    'PLAN_SP',
    '10-SEP-24',
    '24-APR-25',
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'IMP241546',
    'AT160122',
    'CONS_WOR',
    '10-SEP-24',
    '04-NOV-24',
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'IMP241546',
    'AT240126',
    'RA_MAN',
    '05-NOV-24',
    '24-APR-25',
    'Added to the project to ensure no workplace injury happens again.'
);

INSERT INTO "Role History" VALUES (
    'IMP241546',
    'AT241098',
    'CONS_WOR',
    '11-NOV-24',
    '24-APR-25',
    'Replacement for the previous person who suffered an injury on the job.'
);

--------------- IMP251241 ---------------

INSERT INTO "Role History" VALUES (
    'IMP251241',
    'AT130257',
    'CON_MAN',
    '21-JUL-25',
    '12-DEC-25',
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'IMP251241',
    'AT240126',
    'DAT_ANAL',
    '21-JUL-25',
    '12-DEC-25',
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'IMP251241',
    'AT250116',
    'PROJ_MAN',
    '21-JUL-25',
    '12-DEC-25',
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'IMP251241',
    'AT160122',
    'IT_SPEC',
    '21-JUL-25',
    '16-OCT-25',
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'IMP251241',
    'AT241098',
    'IT_SPEC',
    '16-OCT-25',
    '12-DEC-25',
    'Replacement for the previous person who was temporarily suspended after throwing a chair out of frustration.'
);

--------------- IMP250479 ---------------

INSERT INTO "Role History" VALUES (
    'IMP250479',
    'AT190435',
    'CON_MAN',
    SYSDATE,
    DEFAULT,
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'IMP250479',
    'AT240126',
    'INF_ENG',
    SYSDATE,
    DEFAULT,
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'IMP250479',
    'AT250116',
    'URB_DES',
    SYSDATE,
    DEFAULT,
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'IMP250479',
    'AT230528',
    'PLAN_SP',
    SYSDATE,
    DEFAULT,
    DEFAULT
);

--------------- IMP270205 ---------------

INSERT INTO "Role History" VALUES (
    'IMP270205',
    'AT230038',
    'CON_MAN',
    '15-FEB-27',
    DEFAULT,
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'IMP270205',
    'AT240126',
    'ACC',
    '15-FEB-27',
    DEFAULT,
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'IMP270205',
    'AT190435',
    'CONS_WOR',
    '15-FEB-27',
    DEFAULT,
    DEFAULT
);

INSERT INTO "Role History" VALUES (
    'IMP270205',
    'AT130257',
    'RA_MAN',
    '15-FEB-27',
    DEFAULT,
    DEFAULT
);

-------------------- Contractor Company --------------------

INSERT INTO "Contractor Company" VALUES (
    'HP_NZ',
    'Hewlett Packard New Zealand',
    '12 Madden Street',
    'Auckland CBD',
    'Auckland',
    '1010',
    '0800 700 648'
);

INSERT INTO "Contractor Company" VALUES (
    'FUSION_LTD',
    'Fusion Networks LTD',
    '600 Great South Rd',
    'Ellerslie',
    'Auckland',
    '1051',
    '+64 9 573 2000'
);

INSERT INTO "Contractor Company" VALUES (
    'HITACHI_LTD',
    'Hitachi Rail GTS New Zealand Limited',
    '21/29 Customs Street West',
    'Auckland CBD',
    'Auckland',
    '1010',
    '0800 266 276'
);

INSERT INTO "Contractor Company" VALUES (
    'GKD_LTD',
    'GKD Solutions Limited',
    '1 Philson Terrace',
    'Browns Bay',
    'Auckland',
    '0630',
    'contact@gkdsolutions.com'
);

INSERT INTO "Contractor Company" VALUES (
    'BECA_LTD',
    'Beca Limited',
    '124 Halsey Street',
    'Auckland CBD',
    'Auckland',
    '1010',
    '+64 9 300 9000'
);

INSERT INTO "Contractor Company" VALUES (
    'TES_LTD',
    'Traffic Engineering Solutions Limited',
    '54 Wellesley Street',
    'Auckland CBD',
    'Auckland',
    '1010',
    'info@tes.net.nz'
);

-------------------- Contract --------------------

INSERT INTO "Contract" VALUES (
    '345-11-884-TO',
    'Supply Of Spares For AIFS Devices',
    DEFAULT,
    44000.00,
    44710.00,
    '01-FEB-21',
    '01-JUL-21',
    'IMP210358',
    'AT190435',
    'HITACHI_LTD'
);

INSERT INTO "Contract" VALUES (
    '250-14-758-IT',
    'Ritchies Network Infrastructure Upgrade',
    DEFAULT,
    6000.00,
    7052.30,
    '09-MAY-22',
    '27-OCT-22',
    'NEW220970',
    'AT160122',
    'FUSION_LTD'
);

INSERT INTO "Contract" VALUES (
    '754-25-1033-PS',
    'Level Crossing Removals',
    DEFAULT,
    250000.00,
    212204.50,
    '09-MAY-22',
    '27-OCT-22',
    'NEW220970',
    'AT160122',
    'BECA_LTD'
);

INSERT INTO "Contract" VALUES (
    '746-26-035-TPS',
    'Local Board Projects – Scheme And Detailed Design',
    DEFAULT,
    175000.00,
    204174.00,
    '15-AUG-23',
    '12-JAN-24',
    'IMP230860',
    'AT170387',
    'TES_LTD'
);

INSERT INTO "Contract" VALUES (
    '820-26-014-TMS',
    'West Tamaki Road Pedestrian And Cycle Monitoring Services',
    DEFAULT,
    10000.00,
    9295.00,
    '15-AUG-23',
    '12-JAN-24',
    'IMP230860',
    'AT170387',
    'GKD_LTD'
);

INSERT INTO "Contract" VALUES (
    '250-13-782-IT',
    'Maraetai - Aruba Hardware, Software And Support Purchase',
    DEFAULT,
    95000.00,
    98592.86,
    '10-SEP-24',
    '24-APR-25',
    'IMP241546',
    'AT240126',
    'HP_NZ'
);

INSERT INTO "Contract" VALUES (
    '407-17-412-GS',
    'Chorus Fibre Connections For Traffic Controllers',
    DEFAULT,
    9000.00,
    NULL,
    '21-JUL-25',
    '12-DEC-25',
    'IMP251241',
    'AT130257',
    'FUSION_LTD'
);

INSERT INTO "Contract" VALUES (
    '797-26-008-PS',
    'FPDOB NTP Sync Update',
    DEFAULT,
    75000.00,
    NULL,
    '21-JUL-25',
    '12-DEC-25',
    'IMP251241',
    'AT130257',
    'HITACHI_LTD'
);

INSERT INTO "Contract" VALUES (
    '753-26-022-TPS',
    'RW5652 Adjacent To Massey Road - Remedial Works',
    DEFAULT,
    65000.00,
    NULL,
    '23-OCT-25',
    NULL,
    'IMP250479',
    'AT190435',
    'BECA_LTD'
);

INSERT INTO "Contract" VALUES (
    '417-21-028-BT',
    'Railside Avenue Pedestrian And Cycle Monitoring Services',
    DEFAULT,
    2000.00,
    NULL,
    '15-FEB-27',
    NULL,
    'IMP270205',
    'AT230038',
    'GKD_LTD'
);

------------------------- SHOW TABLE EVIDENCE -------------------------

SELECT table_name FROM user_tables;

SELECT * FROM "Location";
SELECT * FROM "Road";
SELECT * FROM "Project";
SELECT * FROM "Road Category";
SELECT * FROM "Project Road";
SELECT * FROM "Staff";
SELECT * FROM "Project Staff";
SELECT * FROM "Role";
SELECT * FROM "Role History";
SELECT * FROM "Contractor Company";
SELECT * FROM "Contract";

SELECT
    constraint_name,
    constraint_type,
    table_name
FROM all_constraints
WHERE (owner = UPPER('wdm4896') OR owner = UPPER('vqq9171'))
AND constraint_name NOT LIKE 'BIN%'
ORDER BY table_name;
