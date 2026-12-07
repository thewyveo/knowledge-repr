% facts are grouped by topic, not by predicate
:- discontiguous person/1, has_motive/2, motive_type/2, fingerprint/1,
                 left_trace/2, found_on/2, sensor_log/1, records_presence/3.
% every fact predicate is dynamic so that experiments can add/remove evidence
:- dynamic murder/1, victim_of/2, occurred_at/2, occurred_during/2,
           person/1, investigator/1, spouse_of/2, relative_of/2, employed_by/2,
           business_partner_of/2, has_motive/2, motive_type/2,
           room/1, outdoor_area/1, part_of/2, adjacent_to/2, next_time/2,
           suffered_injury/2, fatal_injury/1, consistent_with/2, kept_in/2,
           fingerprint/1, left_trace/2, found_on/2,
           phone_log/1, sensor_log/1, records_presence/3, records_no_presence/3,
           observation/5, statement/4, corroborated_by/2, collected_by/2.

% -----
% facts
% -----

% the crime
murder(dante_murder).
victim_of(dante, dante_murder).
occurred_at(dante_murder, library).
occurred_during(dante_murder, t2100).
suffered_injury(dante, stab_wound).
fatal_injury(stab_wound).
consistent_with(letter_opener, stab_wound).
kept_in(letter_opener, study).

% people
person(dante).  person(margaret).  person(james).  person(helen).
person(victor). person(clara).     person(tom).
investigator(inspector_hale). investigator(constable_reyes). investigator(dr_okafor).
person(X) :- investigator(X).

spouse_of(margaret, dante).
relative_of(james, dante).
employed_by(helen, dante). employed_by(clara, dante). employed_by(tom, dante).
business_partner_of(victor, dante).

% motives (value partition: the second argument has exactly one type)
has_motive(margaret, inheritance_motive).    motive_type(inheritance_motive, inheritance).
has_motive(james, debt_motive).              motive_type(debt_motive, debt).
has_motive(helen, dismissal_motive).         motive_type(dismissal_motive, revenge).
has_motive(victor, fraud_exposure_motive).   motive_type(fraud_exposure_motive, concealment).
has_motive(victor, business_stake_motive).   motive_type(business_stake_motive, business_stake).

% space and time
room(library). room(study). room(drawing_room). room(kitchen). room(hall).
outdoor_area(garden).
part_of(library, ground_floor).      part_of(study, ground_floor).
part_of(drawing_room, ground_floor). part_of(kitchen, ground_floor).
part_of(hall, ground_floor).         part_of(ground_floor, oakwood_mansion).
part_of(oakwood_mansion, oakwood_estate). part_of(garden, oakwood_estate).
adjacent_to(library, study).  adjacent_to(library, hall).
adjacent_to(hall, drawing_room). adjacent_to(hall, kitchen). adjacent_to(hall, garden).
next_time(t2000, t2030). next_time(t2030, t2100). next_time(t2100, t2130).

% evidence
fingerprint(fingerprint_helen).   left_trace(helen, fingerprint_helen).
found_on(fingerprint_helen, letter_opener).
fingerprint(fingerprint_victor).  left_trace(victor, fingerprint_victor).
found_on(fingerprint_victor, letter_opener).
phone_log(study_phone_log).
records_presence(study_phone_log, study, t2100).
sensor_log(garden_sensor_log).
records_no_presence(garden_sensor_log, garden, t2100).
sensor_log(library_sensor_log).
records_presence(library_sensor_log, library, t2100).

% observation(Id, Observer, ObservedPerson, Location, Time) (n-ary)
observation(obs_clara_sees_margaret, clara, margaret, drawing_room, t2100).
observation(obs_clara_sees_james,    clara, james,    drawing_room, t2100).
observation(obs_clara_sees_victor,   clara, victor,   study,        t2030).

% statement(Id, Speaker, ClaimedLocation, ClaimedTime) (n-ary)
statement(st_margaret, margaret, drawing_room, t2100).
statement(st_james,    james,    drawing_room, t2100).
statement(st_helen,    helen,    study,        t2100).
statement(st_victor,   victor,   garden,       t2100).
statement(st_clara,    clara,    drawing_room, t2100).
statement(st_tom,      tom,      kitchen,      t2100).
corroborated_by(st_margaret, obs_clara_sees_margaret).
corroborated_by(st_james,    obs_clara_sees_james).
corroborated_by(st_helen,    study_phone_log).

collected_by(fingerprint_helen, dr_okafor). collected_by(fingerprint_victor, dr_okafor).
collected_by(study_phone_log, constable_reyes).
collected_by(garden_sensor_log, constable_reyes).
collected_by(library_sensor_log, constable_reyes).
collected_by(obs_clara_sees_margaret, inspector_hale).
collected_by(obs_clara_sees_james, inspector_hale).
collected_by(obs_clara_sees_victor, inspector_hale).

% -----
% rules
% -----

% transitive & symmetric relations (tabling prevents infinite loops)
:- table before/2, part_of_t/2, connected/2, reachable/2.
before(A, B)    :- next_time(A, B).
before(A, C)    :- before(A, B), before(B, C).
part_of_t(A, B) :- part_of(A, B).
part_of_t(A, C) :- part_of_t(A, B), part_of_t(B, C).
connected(A, B) :- adjacent_to(A, B).
connected(A, B) :- adjacent_to(B, A).
reachable(A, B) :- connected(A, B).
reachable(A, C) :- reachable(A, B), connected(B, C).

% role hierarchy: spouse_of < relative_of < knows
relative(P, Q) :- spouse_of(P, Q).
relative(P, Q) :- relative_of(P, Q).
knows(P, Q)    :- relative(P, Q).
knows(P, Q)    :- employed_by(P, Q).
knows(P, Q)    :- business_partner_of(P, Q).

% the crime
victim(P)        :- victim_of(P, M), murder(M).
crime_scene(L)   :- occurred_at(M, L), murder(M).
time_of_death(T) :- occurred_during(M, T), murder(M).
murder_weapon(W) :- consistent_with(W, I), fatal_injury(I).
family_member(P) :- relative(P, V), victim(V).
confirmed_time_of_death(T) :-
    time_of_death(T), crime_scene(L),
    records_presence(E, L, T), sensor_log(E).

% motives
person_of_interest(P)   :- has_motive(P, _).
strong_motive_person(P) :- has_motive(P, M1), has_motive(P, M2), M1 \= M2.

% evidence & reliability (closed world: no known motive = no motive)
physical_evidence(E) :- fingerprint(E).
physical_evidence(E) :- phone_log(E).
physical_evidence(E) :- sensor_log(E).
reliable_witness(W)  :- person(W), \+ person_of_interest(W), \+ victim(W).
reliable_evidence(E) :- physical_evidence(E).
reliable_evidence(E) :- observation(E, W, _, _, _), reliable_witness(W).

% statements: contradictions are derived, not asserted
false_statement(S) :- % a record shows nobody was there
    statement(S, _, L, T),
    records_no_presence(E, L, T), reliable_evidence(E).
false_statement(S) :- % a reliable sighting places P elsewhere
    statement(S, P, L, T),
    observation(O, _, P, L2, T), reliable_evidence(O), L \= L2.
verified_statement(S) :-
    statement(S, _, _, _), corroborated_by(S, E), reliable_evidence(E),
    \+ false_statement(S).
alibi_statement(S) :-
    statement(S, _, L, T), time_of_death(T), \+ crime_scene(L).
corroborated_alibi(S) :- alibi_statement(S), verified_statement(S).
liar(P)    :- statement(S, P, _, _), false_statement(S).
cleared(P) :- statement(S, P, _, _), corroborated_alibi(S).

% means: a trace on the weapon, or reliably seen where it was kept before the murder
fingerprint_on(P, W) :- left_trace(P, Tr), fingerprint(Tr), found_on(Tr, W).
has_means(P) :- fingerprint_on(P, W), murder_weapon(W).
has_means(P) :-
    observation(O, _, P, L, T), reliable_evidence(O),
    kept_in(W, L), murder_weapon(W), time_of_death(Tod), before(T, Tod).

% motive + means + opportunity
suspect(P)       :- person_of_interest(P), has_means(P), \+ cleared(P).
prime_suspect(P) :- suspect(P), liar(P).
murderer(P)      :- suspect(P), \+ (suspect(Q), Q \= P).

% -----
% competency questions
% -----

cq(1,  L) :- setof(P, victim(P), L).
cq(2,  L) :- setof(W, murder_weapon(W), L).
cq(3,  L) :- setof(P, person_of_interest(P), L).
cq(4,  L) :- setof(P, W^(fingerprint_on(P, W), murder_weapon(W)), L).
cq(5,  L) :- setof(P, prime_suspect(P), L).
cq(6,  L) :- setof(P, S^L0^T^(statement(S, P, L0, T), verified_statement(S)), L).
cq(7,  L) :- setof(P, S^L0^T^(statement(S, P, L0, T), false_statement(S)), L).
cq(8,  L) :- setof(P, cleared(P), L).
cq(9,  L) :- setof(P, reliable_witness(P), L).
cq(10, L) :- setof(P, murderer(P), L).

answer(N, L) :- ( cq(N, L0) -> L = L0 ; L = [] ).

answer_all :-
    forall(between(1, 10, N),
           ( answer(N, L), format("CQ~w~t~6|~w~n", [N, L]) )).
