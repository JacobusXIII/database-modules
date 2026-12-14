--
-- Fill the buffered_*_geometries tables, which are used in the tolerance- implementation.
--
SELECT system.raise_notice('Build: buffered_*_geometries tables @ ' || timeofday());

BEGIN;
	INSERT INTO buffered_assessment_areas_geometries (assessment_area_id, geometry)
	SELECT
		assessment_area_id,
		buffer_with_tolerance_inward(geometry) AS geometry
		
		FROM natura2000_areas

		ORDER BY assessment_area_id
	;
COMMIT;


BEGIN;
	INSERT INTO buffered_natura2000_directive_areas_geometries (natura2000_area_id, natura2000_directive_area_id, geometry)
	SELECT
		natura2000_area_id,
		natura2000_directive_area_id,
		buffer_with_tolerance_inward(geometry) AS geometry

		FROM natura2000_directive_areas

		ORDER BY 
			natura2000_area_id,
			natura2000_directive_area_id
	;
COMMIT;


BEGIN;
	INSERT INTO buffered_habitat_areas_geometries (habitat_area_id, geometry)
	SELECT
		habitat_area_id,
		buffer_with_tolerance_inward(geometry) AS geometry

		FROM habitat_areas

		ORDER BY habitat_area_id
	;
COMMIT;



--
-- habitats and species
--
SELECT system.raise_notice('Build: relevant_habitat_areas @ ' || timeofday());

{multithread on: SELECT assessment_area_id FROM nature.natura2000_areas ORDER BY assessment_area_id}

	-- For the executed multi thread code execution the import_common_into_schema search path schema is not set.
	-- This is the only way I could find to make this code work.
	SET search_path TO 'nature', 'public';

	INSERT INTO relevant_habitat_areas (assessment_area_id, habitat_area_id, habitat_type_id, coverage, geometry)
		SELECT 
			assessment_area_id,
			habitat_area_id,
			habitat_type_id,
			coverage,
			geometry
		
		FROM build_relevant_habitat_areas_view
		
		WHERE assessment_area_id = {assessment_area_id};
	
{/multithread}
