SELECT * 
FROM coviddeaths
WHERE continent IS NOT NULL;

-- Total Cases VS Total Deaths
-- Shows the likelihood of dying of covid in Nigeria
SELECT location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 AS Death_percentage
FROM coviddeaths
WHERE location like '%Nigeria%';

-- Total cases VS population
-- Shows what percentage of the population has gotten COVID
SELECT location, date, total_cases, Population, (total_cases/population)*100 AS PercentofPopulationinfected
FROM coviddeaths
WHERE location like '%Nigeria%';

-- Looking at Countries with the highest infection rate compared to poplation
SELECT location, Population, MAX (total_cases) AS HighestInfectionCount, MAX((total_cases/population))*100 AS PercentofPopulationinfected
FROM coviddeaths
GROUP BY location, population
ORDER BY PercentofPopulationinfected DESC;
--WHERE location like '%Nigeria%';

--This showing the countries with the highest death count per population 
SELECT location, MAX (total_deaths) As TotalDeathCount
FROM coviddeaths
WHERE continent IS NOT NULL
GROUP BY location
ORDER BY TotalDeathCount DESC;

-- LET'S BREAK THINGS DOWN BY CONTINENT (CORRECT WAY)
-- Showing continents with the highest death count per population
SELECT location, MAX (total_deaths) As TotalDeathCount
FROM coviddeaths
WHERE continent IS NULL
GROUP BY location
ORDER BY TotalDeathCount DESC;


-- LET'S BREAK THINGS DOWN BY CONTINENT (YOUTUBER WAY)
-- Showing continents with the highest death count per population
SELECT continent, MAX (total_deaths) As TotalDeathCount
FROM coviddeaths
WHERE continent IS NOT NULL
GROUP BY continent
ORDER BY TotalDeathCount DESC;

-- GLOBAL NUMBERS

SELECT date, SUM(new_cases) AS Total_cases, SUM(new_deaths) AS Total_deaths, SUM(new_deaths)/SUM(new_cases) * 100 AS Death_percentage
FROM coviddeaths
WHERE continent IS NOT NULL
GROUP BY date
ORDER BY 1,2;
--WHERE location like '%Nigeria%';
SELECT SUM(new_cases) AS Total_cases, SUM(new_deaths) AS Total_deaths, SUM(new_deaths)/SUM(new_cases) * 100 AS Death_percentage
FROM coviddeaths
WHERE continent IS NOT NULL
ORDER BY 1,2;

-- Looking at Total Population VS vaccination

SELECT *
FROM coviddeaths AS dea
JOIN covidvaccinations AS vac
ON dea.location = vac.location
AND dea.date = vac.date;

SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(vac.new_vaccinations) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated,
(RollingPeopleVaccnated/population)* 100
FROM coviddeaths AS dea
JOIN covidvaccinations AS vac
ON dea.location = vac.location
AND dea.date = vac.date
WHERE dea.continent IS NOT NULL
ORDER BY 2,3;

-- USE OF CTE

With PopvsVac (Continent, Location, Date, Population, new_vaccinations, RollingPeopleVaccinaed)
AS
(
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(vac.new_vaccinations) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
--,(RollingPeopleVaccnated/population)* 100
FROM coviddeaths AS dea
JOIN covidvaccinations AS vac
ON dea.location = vac.location
AND dea.date = vac.date
WHERE dea.continent IS NOT NULL
--ORDER BY 2,3;
)
SELECT *, (popvsvac.rollingpeoplevaccinaed/population)*100
FROM PopvsVac; 

-- TEMP TABLE

CREATE TEMP TABLE PercentPopulationVaccinated
(
    continent varchar(255),
    location varchar(225),
    date date,
    population numeric,
    new_vaccinations numeric,
    rollingpeoplevaccinated numeric
);

INSERT INTO PercentPopulationVaccinated
SELECT dea.continent,
       dea.location,
       dea.date,
       dea.population,
       vac.new_vaccinations,
       SUM(vac.new_vaccinations) OVER (PARTITION BY dea.location ORDER BY dea.date) AS rollingpeoplevaccinated
FROM coviddeaths AS dea
JOIN covidvaccinations AS vac
  ON dea.location = vac.location
 AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;

SELECT *,
       (rollingpeoplevaccinated / population) * 100 AS percent_population_vaccinated
FROM PercentPopulationVaccinated;

--  creating view to store data for later visualizations 

CREATE VIEW PercentPopulationVaccinated AS  
SELECT dea.continent,
       dea.location,
       dea.date,
       dea.population,
       vac.new_vaccinations,
       SUM(vac.new_vaccinations) OVER (PARTITION BY dea.location ORDER BY dea.date) AS rollingpeoplevaccinated
FROM coviddeaths AS dea
JOIN covidvaccinations AS vac
  ON dea.location = vac.location
 AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;

SELECT *
FROM PercentPopulationVaccinated;

