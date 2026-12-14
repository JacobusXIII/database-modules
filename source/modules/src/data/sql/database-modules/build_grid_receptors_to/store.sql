SELECT system.store_table('grid.receptors_to_assessment_areas', '{data_folder}/export/{tablename}_{datesuffix}.txt');
SELECT system.store_table('grid.receptors_to_critical_deposition_areas', '{data_folder}/export/{tablename}_{datesuffix}.txt');


--
-- Store the rows from receptor_to_*  that are dropped due to the intersect with tolerance.
--
SELECT system.store_query('grid.receptors_to_assessment_areas_non_robust_receptors',
	$$ SELECT
			receptor_id,
			assessment_area_id,
			zoom_level,
			is_robust_intersect,
			surface

		FROM receptors_to_assessment_areas_tolerance

		WHERE is_robust_intersect IS FALSE

		ORDER BY receptor_id, assessment_area_id, zoom_level
	$$,
	'{data_folder}/export/{tablename}_{datesuffix}.txt'
);


SELECT system.store_query('grid.receptors_to_critical_deposition_areas_non_robust_receptors',
	$$ SELECT
			assessment_area_id,
			type,
			critical_deposition_area_id,
			receptor_id,
			zoom_level,
			is_robust_intersect,
			surface,
			receptor_habitat_coverage

		FROM receptors_to_critical_deposition_areas_tolerance

		WHERE is_robust_intersect IS FALSE

		ORDER BY assessment_area_id, type, receptor_id, zoom_level
	$$,
	'{data_folder}/export/{tablename}_{datesuffix}.txt'
);
