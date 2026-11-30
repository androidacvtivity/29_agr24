-- CONTROL: 45-089
-- FORMULA: Cap.I Rind.(1620-1636)
-- Daca COL3 contine date, COL1 si COL2
-- trebuie sa contina date pe acelasi rind.
-- Valorile NULL si 0 se considera celule necompletate.
-- PRIORITATEA: 1
-- STATUT: 1

SELECT DISTINCT
    'Rind.' || D.RIND ||
    ': COL3=' || SUM(D.COL3) ||
    '; COL1=' || NVL(TO_CHAR(SUM(D.COL1)), 'NULL') ||
    '; COL2=' || NVL(TO_CHAR(SUM(D.COL2)), 'NULL') ||
    ' - COL1 si COL2 trebuie completate'
    AS REZULTAT
FROM
    CIS2.VW_DATA_ALL_TEMP D
WHERE
    (D.PERIOADA IN (:PERIOADA)) AND
    (D.CUIIO = :CUIIO) AND
    (D.CUIIO_VERS = :CUIIO_VERS OR :CUIIO_VERS = -1) AND
    (D.FORM = :FORM) AND
    (D.FORM_VERS = :FORM_VERS) AND
    (D.CAPITOL = :CAPITOL OR :CAPITOL = -1) AND
    (D.CAPITOL_VERS = :CAPITOL_VERS OR :CAPITOL_VERS = -1) AND
    (D.ID_MD = :ID_MD OR :ID_MD = -1) AND

    D.FORM IN (45) AND
    D.CAPITOL IN (399) AND
    D.RIND IN (
        '1620', '1621', '1622', '1623', '1624',
        '1625', '1626', '1627', '1628', '1629',
        '1630', '1631', '1632', '1633', '1634',
        '1635', '1636'
    )
GROUP BY
    D.RIND
HAVING
    CIS2.NVAL(SUM(D.COL3)) <> 0
    AND
    (
        CIS2.NVAL(SUM(D.COL1)) = 0
        OR
        CIS2.NVAL(SUM(D.COL2)) = 0
    );
