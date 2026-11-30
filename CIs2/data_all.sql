SELECT *

FROM
  VW_DATA_ALL D
WHERE
  (D.PERIOADA IN (:PERIOADA)          ) AND
--  (D.CUIIO=:CUIIO                ) AND
  (D.CUIIO_VERS=:CUIIO_VERS     OR :CUIIO_VERS = -1) AND
  (D.FORM = :FORM               ) 