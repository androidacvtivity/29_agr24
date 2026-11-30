-- CONTROL: 45-090 - verificare pentru toate unitatile
-- FORMULA: Cap.I COL1 Rind.(1620-1636) >=
-- Cap.VIII (COL1+COL2+COL3+COL4) Rind.(8700-8860), respectiv.
-- Se verifica daca exista date nenule si diferite de zero in Cap.VIII.
-- PRIORITATEA: 1
-- STATUT: 1
-- Model: CIs2/CONTROLS.txt, control 45-081.
SELECT
    T.CUIIO,
    T.RIND_I,
    8700 + (T.RIND_I - 1620) * 10 AS RIND_VIII,
    T.VAL_I AS COL1_CAP_I,
    T.VAL_VIII AS SUMA_CAP_VIII,
    T.VAL_VIII - T.VAL_I AS DIFERENTA,

    'Cap.I Rind.' || T.RIND_I || ': COL1=' || T.VAL_I ||
    ' < Cap.VIII Rind.' || (8700 + (T.RIND_I - 1620) * 10) ||
    ': COL1+COL2+COL3+COL4=' || T.VAL_VIII AS REZULTAT
FROM
(
    SELECT
        D.CUIIO,
        CASE
            WHEN D.CAPITOL = 399 THEN TO_NUMBER(D.RIND)
            WHEN D.CAPITOL = 425 THEN 1620 + (TO_NUMBER(D.RIND) - 8700) / 10
        END AS RIND_I,
        CIS2.NVAL(SUM(CASE WHEN D.CAPITOL = 399
            THEN D.COL1 END)) AS VAL_I,
        CIS2.NVAL(SUM(CASE WHEN D.CAPITOL = 425 THEN
            CIS2.NVAL(D.COL1) + CIS2.NVAL(D.COL2) +
            CIS2.NVAL(D.COL3) + CIS2.NVAL(D.COL4)
        END)) AS VAL_VIII,
        MAX(CASE WHEN D.CAPITOL = 425 AND
            (CIS2.NVAL(D.COL1) <> 0 OR CIS2.NVAL(D.COL2) <> 0 OR
             CIS2.NVAL(D.COL3) <> 0 OR CIS2.NVAL(D.COL4) <> 0)
            THEN 1 ELSE 0 END) AS ARE_DATE_VIII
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
            (D.CAPITOL = 399 AND D.RIND IN (
                '1620','1621','1622','1623','1624','1625',
                '1626','1627','1628','1629','1630','1631',
                '1632','1633','1634','1635','1636'
            ))
            OR
            (D.CAPITOL = 425 AND D.RIND IN (
                '8700','8710','8720','8730','8740','8750',
                '8760','8770','8780','8790','8800','8810',
                '8820','8830','8840','8850','8860'
            ))
        )
    GROUP BY
        D.CUIIO,
        CASE
            WHEN D.CAPITOL = 399 THEN TO_NUMBER(D.RIND)
            WHEN D.CAPITOL = 425 THEN 1620 + (TO_NUMBER(D.RIND) - 8700) / 10
        END
) T
WHERE
    T.ARE_DATE_VIII = 1
    AND T.VAL_I < T.VAL_VIII
ORDER BY
    T.CUIIO,
    T.RIND_I;
