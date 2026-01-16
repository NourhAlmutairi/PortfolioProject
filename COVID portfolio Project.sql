SELECT * 
FROM PortfolioProjects..CovidDeaths
ORDER BY 3,4;
;

--SELECT * 
--FROM PortfolioProjects..CovidVaccinations
--ORDER BY 3,4
--;

--Select Data that we are going to be using:

SELECT Location , date , total_cases , new_cases , total_deaths , population
FROM PortfolioProjects..CovidDeaths
ORDER BY 1 , 2;

--Looking at Total Cases vs Total Deaths
--Show Liklehood of dying if you contract covid in your country

SELECT Location , date , total_cases , total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
FROM PortfolioProjects..CovidDeaths
WHERE location LIKE '%italy%'
ORDER BY 1 , 2;

--Looking at Total Cases vs Population 
--Show what percentage of population got covid
SELECT Location , date , total_cases , population,(total_cases/population)*100 as PercentageOfPopulationInfected  
FROM PortfolioProjects..CovidDeaths
WHERE location LIKE '%saudi%'
ORDER BY 1 , 2;


--Looking at countries with highest infection rate compared to population 
SELECT Location , MAX(total_cases) AS HighestInfection, population,MAX((total_cases/population))*100
AS PercentageOfPopulationInfected
FROM PortfolioProjects..CovidDeaths
--WHERE location LIKE '%saudi%'
GROUP BY Location , population
ORDER BY PercentageOfPopulationInfected DESC;


--Showing Countries with Highest Death Count per Population 
SELECT Location , MAX(cast(total_deaths as int)) AS TotalDeathsCount
FROM PortfolioProjects..CovidDeaths
WHERE continent is not null
GROUP BY Location
ORDER BY TotalDeathsCount DESC;


--LET'S BREAK DOWN BY CONTINENT
-- Showin continents with the highest death count per population

SELECT continent , MAX(cast(total_deaths as int)) AS TotalDeathsCount
FROM PortfolioProjects..CovidDeaths
WHERE continent is not null
GROUP BY continent
ORDER BY TotalDeathsCount DESC;



--Global Numbers 

SELECT SUM(new_cases) as total_cases , SUM(cast(new_deaths as int)) AS new_deaths, 
SUM(cast(new_deaths as int))/SUM(new_cases) *100 as DeathPercentage
FROM PortfolioProjects..CovidDeaths
WHERE continent is not null
ORDER BY 1,2;


--Looking at Total Population vs Vaccinations
--USE CTE
WITH PopvsVac(continent,location,date,population,new_vaccinations,RollingPeopleVaccinated)
as (
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
SUM(CONVERT(int,vac.new_vaccinations))OVER (PARTITION BY dea.location ORDER BY dea.location ,
dea.date) as RollingPeopleVaccinated
FROM PortfolioProjects..CovidDeaths dea
JOIN PortfolioProjects..CovidVaccinations vac
     ON dea.location = vac.location 
	 and dea.date = vac.date
WHERE dea.continent is not null AND vac.new_vaccinations is not null
--ORDER BY 1,2,3
)
SELECT * ,(RollingPeopleVaccinated/population)*100
FROM PopvsVac


--TEMP TABLE
DROP TABLE IF EXISTS #PercentPopulationVaccinated

CREATE TABLE #PercentPopulationVaccinated
(
continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
RollingPeopleVaccinated numeric
)

INSERT INTO #PercentPopulationVaccinated
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
SUM(CONVERT(int,vac.new_vaccinations))OVER (PARTITION BY dea.location ORDER BY dea.location ,
dea.date) as RollingPeopleVaccinated
FROM PortfolioProjects..CovidDeaths dea
JOIN PortfolioProjects..CovidVaccinations vac
     ON dea.location = vac.location 
	 and dea.date = vac.date
WHERE dea.continent is not null AND vac.new_vaccinations is not null
--ORDER BY 1,2,3

SELECT * ,(RollingPeopleVaccinated/population)*100
FROM #PercentPopulationVaccinated


-- Creating view to store data for later visualization 


--DROP VIEW IF EXISTS PercentPopulationVaccinated;

CREATE VIEW PercentPopulationVaccinated AS 
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
SUM(CONVERT(int,vac.new_vaccinations))OVER (PARTITION BY dea.location ORDER BY dea.location ,
dea.date) as RollingPeopleVaccinated
FROM PortfolioProjects..CovidDeaths dea
JOIN PortfolioProjects..CovidVaccinations vac
     ON dea.location = vac.location 
	 and dea.date = vac.date
WHERE dea.continent is not null AND vac.new_vaccinations is not null
--ORDER BY 1,2,3


SELECT *
FROM PercentPopulationVaccinated;