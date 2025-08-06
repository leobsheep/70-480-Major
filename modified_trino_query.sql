WITH filtered_clients AS (
    SELECT 
        id,
        cpf
    FROM 
        trusted.neonpottencial.dbo_client c
    WHERE 
    	c.date > date_add('day', -1, current_date) and
        c.status = 1 AND 
        c.typeid = 1
),
prospect_data AS (
    SELECT 
        fc.id AS clientid,
		pu.person_uuid as personUuid,
        cr.prospect_uuid AS prospectUuid,
        fa.partner_uuid AS partnerUuid,
        fc.cpf
    FROM 
        filtered_clients fc
    INNER JOIN 
        trusted.neonpottencial.dbo_PERSON_UNIFIED pu ON fc.id = pu.table_id
    INNER JOIN 
        trusted.neonpottencial.dbo_clientregister cr ON fc.cpf = cr.cpf
    LEFT OUTER JOIN 
        hive.registration_analysis.dbo_face_analysis fa ON 
        fa.owner_identifier_uuid = cr.prospect_uuid
        AND fa.source_partner_ds != 'Serasa'
),
person_data AS (
    SELECT 
        fc.id AS clientid,
		pu.person_uuid as personUuid,
        cr.prospect_uuid AS prospectUuid,
        fa.partner_uuid AS partnerUuid,
        fc.cpf
    FROM 
        filtered_clients fc
    INNER JOIN 
        trusted.neonpottencial.dbo_PERSON_UNIFIED pu ON fc.id = pu.table_id
    INNER JOIN 
        trusted.neonpottencial.dbo_clientregister cr ON fc.cpf = cr.cpf
    LEFT OUTER JOIN 
        hive.registration_analysis.dbo_face_analysis fa ON 
        fa.owner_identifier_uuid = LOWER(pu.person_uuid)
        AND fa.source_partner_ds != 'Serasa'
),
union_data AS (
    SELECT clientid, personUuid, prospectUuid, partnerUuid, cpf
    FROM prospect_data
    UNION
    SELECT clientid, personUuid, prospectUuid, partnerUuid, cpf
    FROM person_data
)
SELECT 
    fc.id,
    fc.cpf
FROM 
    filtered_clients fc
WHERE 
    fc.cpf NOT IN (
        SELECT cpf 
        FROM union_data 
        WHERE cpf IS NOT NULL
    )