SELECT * from CovidVaccinations
SELECT * from CovidDeaths
order by 3,4

SELECT location, date, total_cases, new_cases, total_deaths, population 
from CovidDeaths
order by 1, 2


Total cases vs total death

SELECT location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
from CovidDeaths
order by 1, 2


--Total cases vs population

SELECT location, date, total_cases, population, (total_deaths/population)*100 as DeathPercentage
from CovidDeaths
--where location like '%states%'
order by 1, 2


--country with highest infection rate need help with this

SELECT location, population, (max(total_cases) as HighestInfectionC,
Max((total_cases/population))*100 as PercentInfected
from CovidDeaths
group by location, population
order by PercentInfected desc


SELECT 
    location, population,
    ISNULL(MAX(CAST(total_cases AS BIGINT)), 0) AS HighestInfectionC,
    MAX(
        (CAST(total_cases AS FLOAT) / NULLIF(CAST(population AS FLOAT), 0)) * 100
    ) AS PercentInfected  FROM CovidDeaths
GROUP BY location, population
ORDER BY PercentInfected desc


-- countries with the highest death count

SELECT location, max(total_deaths) as totaldeathcount
from CovidDeaths
where continent is not null
group by location
order by totaldeathcount desc


--continent
--highest deathcount by population
SELECT continent, max(total_deaths) as totaldeathcount
from CovidDeaths
where continent is not null
group by continent
order by totaldeathcount desc

--global

SELECT date, sum(new_cases) as total_cases, sum(cast(new_deaths as int)) as total_deaths, sum(cast(new_deaths as int))/sum(new_cases)*100 as DeathPercentage
from CovidDeaths
where continent is not null
group by date
order by 1, 2

SELECT *
from CovidDeaths dea
join CovidVaccinations vac
   on dea.location = vac.location
   and dea.date = vac.date


   SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
from CovidDeaths dea
join CovidVaccinations vac
   on dea.location = vac.location
   and dea.date = vac.date
   where dea.continent is not null
   order by 2,3


    SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
    sum(convert(int,vac.new_vaccinations)) over (Partition by dea.location 
    Order by dea.location, dea.date)
    as Rollingpeoplevaccinations,
   -- (Rollingpeoplevaccinated/Polulation)*100
from CovidDeaths dea
join CovidVaccinations vac
   on dea.location = vac.location
   and dea.date = vac.date
   where dea.continent is not null
   order by 2,3

  --USE CTE

  with popvsvac (continent, Location, Date, Population, New_vaccinations, Rollingpeoplevaccinated)
  as
  (
  SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
    sum(convert(int,vac.new_vaccinations)) over (Partition by dea.location 
    Order by dea.location, dea.date)
    as Rollingpeoplevaccinated
     -- (Rollingpeoplevaccinated/Polulation)*100
from CovidDeaths dea
join CovidVaccinations vac
   on dea.location = vac.location
   and dea.date = vac.date
   where dea.continent is not null
  -- order by 2,3
   )
   Select *, (Rollingpeoplevaccinated/Population)*100
   from popvsvac


   creating view to store date for later visualization 
   
   create view PercentagePopulationVaccinated as
   SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
    sum(convert(int,vac.new_vaccinations)) over (Partition by dea.location 
    Order by dea.location, dea.date)
    as Rollingpeoplevaccinated
     -- (Rollingpeoplevaccinated/Polulation)*100
from CovidDeaths dea
join CovidVaccinations vac
   on dea.location = vac.location
   and dea.date = vac.date
   where dea.continent is not null
  -- order by 2,3

  Select *
from PercentagePopulationVaccinated