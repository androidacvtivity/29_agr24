-- CONTROL: 45-091 - verificare pentru toate unitatile
-- FORMULA: Cap.II COL1 Rind.(7100-7130,7200-7260) >=
-- Cap.VII (COL1+COL3+COL5+COL7) Rind.(8500-8530,8600-8660), respectiv.
-- Se verifica daca exista date nenule si diferite de zero in coloanele respective din Cap.VII.
-- PRIORITATEA: 1
-- STATUT: 1
-- Model: CIs2/45-090.sql
SELECT
    T.CUIIO,
    T.RIND_II,
    T.RIND_II + 1400 AS RIND_VII,
    T.VAL_II AS COL1_CAP_II,
    T.VAL_VII AS SUMA_CAP_VII,
    T.VAL_VII - T.VAL_II AS DIFERENTA,

    'Cap.II Rind.' || T.RIND_II || ': COL1=' || T.VAL_II ||
    ' < Cap.VII Rind.' || (T.RIND_II + 1400) ||
    ': COL1+COL3+COL5+COL7=' || T.VAL_VII AS REZULTAT
FROM
(
    SELECT
        D.CUIIO,
        CASE
            WHEN D.CAPITOL = 401 THEN TO_NUMBER(D.RIND)
            WHEN D.CAPITOL = 424 THEN TO_NUMBER(D.RIND) - 1400
        END AS RIND_II,
        CIS2.NVAL(SUM(CASE WHEN D.CAPITOL = 401
            THEN D.COL1 END)) AS VAL_II,
        CIS2.NVAL(SUM(CASE WHEN D.CAPITOL = 424 THEN
            CIS2.NVAL(D.COL1) + CIS2.NVAL(D.COL3) +
            CIS2.NVAL(D.COL5) + CIS2.NVAL(D.COL7)
        END)) AS VAL_VII,
        MAX(CASE WHEN D.CAPITOL = 424 AND
            (CIS2.NVAL(D.COL1) <> 0 OR CIS2.NVAL(D.COL3) <> 0 OR
             CIS2.NVAL(D.COL5) <> 0 OR CIS2.NVAL(D.COL7) <> 0)
            THEN 1 ELSE 0 END) AS ARE_DATE_VII
    FROM CIS2.VW_DATA_ALL_TEMP D
    WHERE
        (D.PERIOADA IN (:PERIOADA)) AND
        (D.CUIIO_VERS = :CUIIO_VERS OR :CUIIO_VERS = -1) AND
        (D.FORM = :FORM) AND
        (D.FORM_VERS = :FORM_VERS) AND
        (D.CAPITOL = :CAPITOL OR :CAPITOL = -1) AND
        (D.CAPITOL_VERS = :CAPITOL_VERS OR :CAPITOL_VERS = -1) AND
        (D.ID_MD = :ID_MD OR :ID_MD = -1) AND
        D.FORM IN (45) AND
        (
            (D.CAPITOL = 401 AND D.RIND IN (
                '7100','7110','7120','7130',
                '7200','7210','7220','7230','7240','7250','7260'
            ))
            OR
            (D.CAPITOL = 424 AND D.RIND IN (
                '8500','8510','8520','8530',
                '8600','8610','8620','8630','8640','8650','8660'
            ))
        )
    GROUP BY
        D.CUIIO,
        CASE
            WHEN D.CAPITOL = 401 THEN TO_NUMBER(D.RIND)
            WHEN D.CAPITOL = 424 THEN TO_NUMBER(D.RIND) - 1400
        END
) T
WHERE
    T.ARE_DATE_VII = 1
    AND T.VAL_II < T.VAL_VII
ORDER BY
    T.CUIIO,
    T.RIND_II;
