-- Sample data for schema.ddl 
set search_path to recording;

-- 12 studios; studios 11 and 12 never host a session.
insert into Studio (studioID, name, address)
select s, 'Studio ' || s, s || ' Queen St W' from generate_series(1,12) s;

-- 80 people. People 1-12 act as engineers (assigned to sessions, hold certifications).
insert into Person (personID, name, email, phone)
select p, 'Person ' || p, 'p' || p || '@mail.com', '416-555-' || lpad(p::text,4,'0')
from generate_series(1,80) p;

insert into Certification (certificationID, certificationName, organizationName)
select c, 'Certification ' || c, 'Org ' || (c % 3 + 1) from generate_series(1,8) c;

-- Each engineer holds two certifications.
insert into Holds
select distinct e, (e % 8) + 1 from generate_series(1,12) e
union
select distinct e, ((e + 3) % 8) + 1 from generate_series(1,12) e;

-- 60 sessions at studios 1-10. 5-hour evening sessions, so they run past midnight.
insert into Session (sessionID, studioID, startDate, startTime, endDate, endTime, fee)
select i, 1 + (i % 10),
       date '2026-01-01' + i, time '20:00',
       date '2026-01-02' + i, time '01:00',
       200 + (i * 37) % 400
from generate_series(1,60) i;

-- Each session has 1 engineer; every 3rd has 2; every 5th has 3.
insert into AssignedTo
select i, ((i - 1) % 12) + 1 from generate_series(1,60) i
union
select i, ((i + 4) % 12) + 1 from generate_series(1,60) i where i % 3 = 0
union
select i, ((i + 8) % 12) + 1 from generate_series(1,60) i where i % 5 = 0;

-- 20 bands, each with 3 members.
insert into Band (bandID, name)
select b, 'Band ' || b from generate_series(1,20) b;

insert into MemberOf
select p, b from generate_series(1,20) b, lateral (values (b), (b + 20), (b + 40)) m(p);

-- People 1-60 each perform in 3 sessions (every session gets at least one performer).
insert into Perform
select distinct p, ((p * m) % 60) + 1
from generate_series(1,60) p, (values (1),(7),(11)) t(m);

-- Bands feature in 1-5 sessions each, spread across different studios.
insert into Features
select distinct ((b * 5 + k * 13) % 60) + 1, b
from generate_series(1,20) b, generate_series(0,4) k
where k < 1 + (b % 5);

-- Two segments per session, except session 5 where nothing was recorded.
insert into RecordingSegment (segmentID, sessionID, length, format)
select i, (i % 60) + 1, 120 + (i * 17) % 300, case when i % 2 = 0 then 'wav' else 'mp3' end
from generate_series(1,120) i
where (i % 60) + 1 <> 5;

-- 30 tracks, 10 albums. Every album has 3+ tracks; every 4th track is also on a second album.
insert into Track (trackID, name) select t, 'Track ' || t from generate_series(1,30) t;
insert into Album (albumID, name, releaseDate)
select a, 'Album ' || a, date '2026-06-01' + a * 14 from generate_series(1,10) a;

insert into Contains
select ((t - 1) % 10) + 1, t from generate_series(1,30) t
union
select ((t + 3) % 10) + 1, t from generate_series(1,30) t where t % 4 = 0;

-- Each track is built from up to 3 segments (some segments are unused).
insert into Includes
select t, s.segmentID
from generate_series(1,30) t
join RecordingSegment s on s.segmentID in (t, t + 30, t + 60);

-- Each studio has had 3 managers; some people manage several studios.
insert into Management (personID, studioID, startDate)
select ((s * 3 + k) % 10) + 13, s, date '2020-01-01' + k * 400
from generate_series(1,12) s, generate_series(0,2) k;

-- Explicit ids were used above, so move the serial counters past them.
select setval(pg_get_serial_sequence('recording.studio','studioid'),               (select max(studioID) from Studio));
select setval(pg_get_serial_sequence('recording.person','personid'),               (select max(personID) from Person));
select setval(pg_get_serial_sequence('recording.session','sessionid'),             (select max(sessionID) from Session));
select setval(pg_get_serial_sequence('recording.band','bandid'),                   (select max(bandID) from Band));
select setval(pg_get_serial_sequence('recording.certification','certificationid'),(select max(certificationID) from Certification));
select setval(pg_get_serial_sequence('recording.recordingsegment','segmentid'),    (select max(segmentID) from RecordingSegment));
select setval(pg_get_serial_sequence('recording.track','trackid'),                 (select max(trackID) from Track));
select setval(pg_get_serial_sequence('recording.album','albumid'),                 (select max(albumID) from Album));
