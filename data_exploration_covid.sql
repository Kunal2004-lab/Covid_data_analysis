--Initial Data Inspection
SELECT *
FROM CovidDeaths$;


--Core Columns Used for Analysis
SELECT 
    location,
    date,
    total_cases,
    new_cases,
    total_deaths,
    population
FROM CovidDeaths$
ORDER BY location, date;


--Total Cases vs Total Deaths
SELECT 
    location,
    date,
    total_cases,
    new_cases,
    total_deaths,
    population,
    (total_deaths / total_cases) * 100 AS DeathPercentage
FROM 
    ..CovidDeaths$
ORDER BY 
    1, 2;


--Death Percentage – India Focus
SELECT 
    location,
    date,
    total_cases,
    total_deaths,
    (total_deaths  / total_cases )*100 AS DeathPercentage
FROM CovidDeaths$
WHERE location = 'India'
ORDER BY date;

--Percentage of Population Infected
SELECT 
    location,
    date,
    population,
    total_cases,
    (total_cases * 100.0) / NULLIF(population, 0) AS InfectedPopulationPercentage
FROM CovidDeaths$
WHERE continent IS NOT NULL
ORDER BY location, date;


--Countries with Highest Infection Rate
SELECT 
    location,
    population,
    MAX(total_cases) AS HighestInfectedCases,
    MAX((total_cases * 100.0) / NULLIF(population, 0)) AS MaxInfectionRate
FROM CovidDeaths$
WHERE continent IS NOT NULL
GROUP BY location, population
ORDER BY MaxInfectionRate DESC;


--Countries with Highest Death Count
SELECT 
    location,
    population,
    MAX(CAST(total_deaths AS INT)) AS TotalDeaths
FROM CovidDeaths$
WHERE continent IS NOT NULL
GROUP BY location, population
ORDER BY TotalDeaths DESC;


--Death Count by Continent
SELECT 
    continent,
    MAX(CAST(total_deaths AS INT)) AS TotalDeaths
FROM CovidDeaths$
WHERE continent IS NOT NULL
GROUP BY continent
ORDER BY TotalDeaths DESC;


--Global COVID Numbers
SELECT 
    SUM(new_cases) AS GlobalCases,
    SUM(CAST(new_deaths AS INT)) AS GlobalDeaths,
    (SUM(CAST(new_deaths AS INT)) * 100.0) / NULLIF(SUM(new_cases), 0) AS GlobalDeathPercentage
FROM CovidDeaths$
WHERE continent IS NOT NULL;


--Population vs Vaccination Analysis
SELECT 
    dea.continent,
    dea.location,
    dea.date,
    dea.population,
    vac.new_vaccinations,
    SUM(CAST(vac.new_vaccinations AS INT))
        OVER (PARTITION BY dea.location ORDER BY dea.date) AS RollingPeopleVaccinated
FROM CovidDeaths$ dea
JOIN CovidVaccinations$ vac
    ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL
ORDER BY dea.location, dea.date;


--Vaccinated Population Percentage (CTE)
WITH PopulationVsVaccination AS (
    SELECT 
        dea.continent,
        dea.location,
        dea.date,
        dea.population,
        vac.new_vaccinations,
        SUM(CAST(vac.new_vaccinations AS INT))
            OVER (PARTITION BY dea.location ORDER BY dea.date) AS RollingPeopleVaccinated
    FROM CovidDeaths$ dea
    JOIN CovidVaccinations$ vac
        ON dea.location = vac.location
        AND dea.date = vac.date
    WHERE dea.continent IS NOT NULL
)
SELECT 
    *,
    (RollingPeopleVaccinated * 100.0) / NULLIF(population, 0) AS VaccinatedPercentage
FROM PopulationVsVaccination;


--Final View for Visualization (Tableau / Power BI)
DROP VIEW IF EXISTS PercentPopulationVaccinated;
GO

CREATE VIEW PercentPopulationVaccinated AS
SELECT 
    dea.continent,
    dea.location,
    dea.date,
    dea.population,
    vac.new_vaccinations,
    SUM(CAST(vac.new_vaccinations AS INT))
        OVER (PARTITION BY dea.location ORDER BY dea.date) AS RollingPeopleVaccinated
FROM CovidDeaths$ dea
JOIN CovidVaccinations$ vac
    ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;
GO

SELECT *
FROM PercentPopulationVaccinated;
