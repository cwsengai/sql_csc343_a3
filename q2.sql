-- Q2: Which bands are "well travelled" (at least 3 sessions
-- across at least 2 different studios) with their average session fee.
SET search_path TO recording;

SELECT b.bandID,
       b.name,
       COUNT(DISTINCT s.sessionID)  AS numSessions,
       COUNT(DISTINCT s.studioID)   AS numStudios,
       ROUND(AVG(s.fee), 2)         AS avgFee
FROM Band b
JOIN Features f ON f.bandID = b.bandID
JOIN Session s  ON s.sessionID = f.sessionID
GROUP BY b.bandID, b.name
HAVING COUNT(DISTINCT s.sessionID) >= 3
   AND COUNT(DISTINCT s.studioID)  >= 2
ORDER BY numSessions DESC, avgFee DESC, b.bandID;
