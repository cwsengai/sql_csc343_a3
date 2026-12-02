-- Q3: Which performers continuously land gigs with above average pay?
-- For each person, count the sessions they performed in where the fee is above the
-- average fee of that session's studio.
SET search_path TO recording;

SELECT p.personID,
       p.name,
       COUNT(*)      AS numAboveAvgSessions,
       MAX(s.fee)    AS bestFee
FROM Person p
JOIN Perform pf ON pf.personID = p.personID
JOIN Session s  ON s.sessionID = pf.sessionID
WHERE s.fee > (SELECT AVG(s2.fee)
               FROM Session s2
               WHERE s2.studioID = s.studioID)
GROUP BY p.personID, p.name
ORDER BY numAboveAvgSessions DESC, bestFee DESC, p.personID;
