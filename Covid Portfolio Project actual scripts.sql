

SELECT *
FROM PortfolioProject..CovidDeaths
--GROUP BY location
where continent is not null
ORDER BY total_deaths desc




-- Looking at Total Cases vs Total Deaths
-- Shows Likelyhood of dying if you contract covid in your country

SELECT Location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 AS DeathPercentage
FROM PortfolioProject..CovidDeaths
WHERE Location like '%states%'
ORDER BY 1,2



-- looking at the total cases vs population
-- Percentage of the population that got covid 

SELECT Location, date, total_cases, population, (total_cases/population)*100 AS PercentPopulationInfected
FROM PortfolioProject..CovidDeaths
WHERE LOCATION LIKE '%states%'
ORDER BY 1,2



-- Looking at ccountries with Highest Infection Rate compared to Population

SELECT Location, population, MAX(Total_cases) AS HighestInfectionCount, MAX((total_cases/population))*100 AS PercentPopulationInfected
FROM PortfolioProject..CovidDeaths
GROUP BY Location, population
ORDER BY PercentPopulationInfected desc



-- showing countries with the highest death count per population

SELECT Location, MAX(TRY_CAST(total_deaths AS float)) AS TotalDeathCount
FROM PortfolioProject..CovidDeaths
WHERE continent is not NULL
GROUP BY Location
order by TotalDeathCount desc







-- NOW INTO CONTINENT
-- Showing continents with the highest death count

SELECT continent, MAX(TRY_CAST(total_deaths AS float)) AS TotalDeathCount
FROM PortfolioProject..CovidDeaths
WHERE continent is not NULL
GROUP BY continent
order by TotalDeathCount desc



-- Globally 

SELECT date, SUM(New_cases) as Total_Cases, SUM(cast(New_deaths as int)) AS Total_Deaths, SUM(cast(New_deaths as int))/SUM(New_cases)*100 AS DeathPercentage
FROM PortfolioProject..CovidDeaths
WHERE continent is not NULL
GROUP BY date
order by 1,2





SELECT SUM(New_cases) as Total_Cases, SUM(cast(New_deaths as int)) AS Total_Deaths, SUM(cast(New_deaths as int))/SUM(New_cases)*100 AS DeathPercentage
FROM PortfolioProject..CovidDeaths
WHERE continent is not NULL
--GROUP BY date
order by 1,2



select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(try_cast(vac.new_vaccinations AS float)) over (partition by dea.location ORDER BY DEA.LOCATION, DEA.DATE) AS RollingPeopleVaccinated
from PortfolioProject..CovidDeaths dea
join portfolioproject..covidvaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
	where dea.continent is not null
	order by 2,3




-- USING CTE

WITH PopVsVac (continent, location, date, population, new_vaccinations, RollingPeopleVaccinated) 
as ( 
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(convert(int,vac.new_vaccinations)) over (partition by dea.location ORDER BY DEA.LOCATION, DEA.DATE) AS RollingPeopleVaccinated
from PortfolioProject..CovidDeaths dea
join portfolioproject..covidvaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--	order by 2,3
)
select *, (RollingPeopleVaccinated/population)*100
from PopVsVac





--Using TEMP TABLE


Drop Table if exists #PercentPopulationVaccinated
CREATE TABLE #PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric, 
New_Vaccinations numeric,
RollingPeopleVaccinated numeric
)

select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(convert(int,vac.new_vaccinations)) over (partition by dea.location ORDER BY DEA.LOCATION, DEA.DATE) AS RollingPeopleVaccinated
from PortfolioProject..CovidDeaths dea
join portfolioproject..covidvaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
--where dea.continent is not null
--	order by 2,3
 
 select *, (RollingPeopleVaccinated/population)*100
from #PercentPopulationVaccinated




-- Creating view to store Data later for visualizations



Create view PercentPopulationVaccinated as
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(convert(int,vac.new_vaccinations)) over (partition by dea.location ORDER BY DEA.LOCATION, DEA.DATE) AS RollingPeopleVaccinated
from PortfolioProject..CovidDeaths dea
join portfolioproject..covidvaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--	order by 2,3



