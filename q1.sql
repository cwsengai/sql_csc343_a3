-- Q1: How much money and recorded audio does each studio produce?
-- Includes studios that have never hosted a session.
SET search_path TO recording;

DROP VIEW IF EXISTS SessionSummary CASCADE;

-- For each session, get fee and total recorded seconds
CREATE VIEW SessionSummary AS
SELECT s.sessionID, s.studioID, s.fee,
       COALESCE(SUM(r.length), 0) AS recordedSeconds
FROM Session s LEFT JOIN RecordingSegment r ON r.sessionID = s.sessionID
GROUP BY s.sessionID, s.studioID, s.fee;

SELECT st.studioID,
       st.name,
       COUNT(ss.sessionID)                 AS numSessions,
       COALESCE(SUM(ss.fee), 0)            AS totalRevenue,
       COALESCE(SUM(ss.recordedSeconds),0) AS totalRecordedSeconds
FROM Studio st LEFT JOIN SessionSummary ss ON ss.studioID = st.studioID
GROUP BY st.studioID, st.name
ORDER BY totalRevenue DESC, st.studioID;
