drop schema if exists recording cascade;
create schema recording;
set search_path to recording;

-- =====================================================================
-- CSC343 Assignment 3, Part 2: Recording studio schema
-- =====================================================================

create table Studio (
  studioID serial primary key,
  name     text not null,
  address  text not null
);

create table Person (
  personID serial primary key,
  name     text not null,
  email    text not null,
  phone    text not null
);

-- A recording session at one studio.
-- Books (Studio 0..N -- Session 1..1): merged into Session via studioID.
-- A session can end on a later date than it starts (e.g. past midnight),
-- so it has both a start date and an end date.
-- Enforces that no two sessions at the same studio share a start date and time.
create table Session (
  sessionID   serial primary key,
  studioID    integer not null references Studio,
  startDate   date not null,   
  startTime   time not null,
  endDate     date not null,
  endTime     time not null,
  fee         numeric(10,2) not null check (fee >= 0),
  check ((startDate, startTime) < (endDate, endTime)),
  unique (studioID, startDate, startTime)
);

-- A period of management of a studio by a person.
-- Has (Studio 1..N -- Manages 1..1) and Serves (Manages 1..1 -- Person 0..N):
-- both merged into Management via studioID and personID.
-- No endDate: a manager stays in the role until the next manager's startDate,
-- so gaps and overlaps are impossible by construction.
-- manageID is a surrogate key because a person may manage the same studio
-- in more than one period.
create table Management (
  manageID  serial primary key,
  personID  integer not null references Person,
  studioID  integer not null references Studio,
  startDate date not null,
  unique (studioID, startDate)
);

create table Band (
  bandID serial primary key,
  name   text not null
);

create table Certification (
  certificationID   serial primary key,
  certificationName text not null,
  organizationName  text not null
);

-- A piece of audio recorded in a session.
-- Produces (Session 0..N -- RecordingSegment 1..1): merged into
-- RecordingSegment via sessionID. length is in seconds.
create table RecordingSegment (
  segmentID serial primary key,
  sessionID integer not null references Session,
  length    integer not null check (length > 0),
  format    text not null
);

create table Track (
  trackID serial primary key,
  name    text not null
);

create table Album (
  albumID     serial primary key,
  name        text not null,
  releaseDate date not null
);

-- ---------------------------------------------------------------------
-- Many-to-many relationships
-- ---------------------------------------------------------------------

-- Person (as sound/recording engineer) is assigned to Session.
create table AssignedTo (
  sessionID integer references Session,
  personID  integer references Person,
  primary key (sessionID, personID)
);

-- Person performs in Session (individually, not band).
create table Perform (
  personID  integer references Person,
  sessionID integer references Session,
  primary key (personID, sessionID)
);

-- Session features Band.
create table Features (
  sessionID integer references Session,
  bandID    integer references Band,
  primary key (sessionID, bandID)
);

-- Person is a member of Band.
create table MemberOf (
  personID integer references Person,
  bandID   integer references Band,
  primary key (personID, bandID)
);

-- Person holds Certification.
create table Holds (
  personID        integer references Person,
  certificationID integer references Certification,
  primary key (personID, certificationID)
);

-- Album contains Track (a track may be on several albums).
create table Contains (
  albumID integer references Album,
  trackID integer references Track,
  primary key (albumID, trackID)
);

-- Track includes RecordingSegment (a segment may be on several tracks, or none).
create table Includes (
  trackID   integer references Track,
  segmentID integer references RecordingSegment,
  primary key (trackID, segmentID)
);

-- =====================================================================
-- Constraint notes:
-- =====================================================================

-- Not enforced
-- 1. Each session has at least 1 and at most 3 engineers (AssignedTo).
--    Not enforced: needs an assertion/trigger (the minimum would be circular
--    with Session; the maximum requires counting rows).
-- 2. Only sound engineers may hold certifications. Recording engineer and
--    sound engineer are the same thing, so "engineer" means "appears in
--    AssignedTo". Not enforced: needs an assertion/trigger.
-- 3. Each session has at least one person playing, directly (Perform) or
--    through a featured band's members. Not enforced: cross-table existence
--    check.
-- 4. Every band has at least one member (MemberOf). Not enforced: circular
--    with Band.
-- 5. Every track appears on at least one album, and every album contains at
--    least two tracks (Contains). Not enforced: needs assertions/triggers.
-- 6. Every studio has at least one manager (Has). Not enforced: circular
--    with Studio.

-- Enforced
-- 7. Everyone booked to play at a session plays on every segment it produced.
--    Not stored: it is derived from Perform, Features, MemberOf and
--    RecordingSegment, so a PlaysOn table would be redundant.
-- 8. Management has no gaps and no overlaps: enforced by design (only
--    startDate is stored), plus unique (studioID, startDate).
-- 9. No two sessions at a studio share a start date/time: enforced by
--    unique (studioID, startDate, startTime) on Session.
