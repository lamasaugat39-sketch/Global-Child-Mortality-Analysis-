# =========================================================
# GLOBAL CHILD MORTALITY VISUAL ANALYTICS
# SCRIPT 3: MYSQL SETUP AND DATA LOADING
# =========================================================
library(DBI)
library(RMySQL)
library(readr)
library(dotenv)
# ---------------------------------------------------------
# 1. LOAD ENVIRONMENT VARIABLES
# ---------------------------------------------------------
dotenv::load_dot_env(
file = file.path(getwd(), ".env")
)
mysql_host <- Sys.getenv("MYSQL_HOST")
mysql_port <- as.integer(Sys.getenv("MYSQL_PORT"))
mysql_database <- Sys.getenv("MYSQL_DATABASE")
mysql_user <- Sys.getenv("MYSQL_USER")
mysql_password <- Sys.getenv("MYSQL_PASSWORD")
# ---------------------------------------------------------
# 2. CONNECT TO MYSQL SERVER
# ---------------------------------------------------------
con_server <- dbConnect(
RMySQL::MySQL(),
host = mysql_host,
port = mysql_port,
user = mysql_user,
password = mysql_password
)
# ---------------------------------------------------------
# 3. CREATE DATABASE
# ---------------------------------------------------------
dbExecute(
con_server,
paste0(
"CREATE DATABASE IF NOT EXISTS ",
mysql_database
)
)
dbDisconnect(con_server)
# ---------------------------------------------------------
# 4. CONNECT TO PROJECT DATABASE
# ---------------------------------------------------------
con <- dbConnect(
RMySQL::MySQL(),
host = mysql_host,
port = mysql_port,
user = mysql_user,
password = mysql_password,
dbname = mysql_database
)
# ---------------------------------------------------------
# 5. CREATE TABLE
# ---------------------------------------------------------
dbExecute(
con,
"
CREATE TABLE IF NOT EXISTS fact_child_mortality (
country_code VARCHAR(10) NOT NULL,
country VARCHAR(150) NOT NULL,
year INT NOT NULL,
mortality_rate DOUBLE,
dtp3 DOUBLE,
income_per_capita DOUBLE,
PRIMARY KEY (country_code, year)
)
"
)
# ---------------------------------------------------------
# 6. IMPORT INTEGRATED DATA
# ---------------------------------------------------------
integrated_data <- read_csv(
file.path(
getwd(),
"data",
"processed",
"global_child_mortality_integrated.csv"
)
)
# ---------------------------------------------------------
# 7. LOAD DATA INTO MYSQL
# ---------------------------------------------------------
# Clear existing table records
dbExecute(
con,
"DELETE FROM fact_child_mortality"
)
# Load the new integrated dataset
dbWriteTable(
con,
"fact_child_mortality",
integrated_data,
append = TRUE,
row.names = FALSE
)
# ---------------------------------------------------------
# 8. VALIDATE DATA
# ---------------------------------------------------------
dbGetQuery(
con,
"SELECT COUNT(*) AS total_records
FROM fact_child_mortality"
)
dbGetQuery(
con,
"SELECT COUNT(DISTINCT country_code) AS countries
FROM fact_child_mortality"
)
dbGetQuery(
con,
"SELECT MIN(year) AS first_year,
MAX(year) AS last_year
FROM fact_child_mortality"
)
# ---------------------------------------------------------
# 9. CLOSE CONNECTION
# ---------------------------------------------------------
dbDisconnect(con)
# =========================================================
# END OF SCRIPT 3
# =========================================================
