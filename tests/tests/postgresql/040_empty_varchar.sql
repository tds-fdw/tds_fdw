DROP FOREIGN TABLE IF EXISTS @PSCHEMANAME.empty_varchar;

CREATE FOREIGN TABLE @PSCHEMANAME.empty_varchar (id int, value varchar(255))
        SERVER mssql_svr
        OPTIONS (query 'SELECT 1 AS id, CAST('''' AS varchar(255)) AS value
                        UNION ALL SELECT 2, CAST(NULL AS varchar(255))');

DO $$
DECLARE
        null_flags boolean[];
        lengths integer[];
BEGIN
        SELECT array_agg(value IS NULL ORDER BY id),
               array_agg(octet_length(value) ORDER BY id)
          INTO null_flags, lengths
          FROM @PSCHEMANAME.empty_varchar;

        IF null_flags IS DISTINCT FROM ARRAY[false, true]
           OR lengths IS DISTINCT FROM ARRAY[0, NULL::integer] THEN
                RAISE EXCEPTION 'Unexpected varchar results: IS NULL %, octet_length %',
                                null_flags, lengths;
        END IF;
END
$$;
