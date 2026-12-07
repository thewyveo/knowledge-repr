% new / missing evidence
scenario(baseline).
scenario(clara_motive) :- % new evidence: clara had a motive
    assertz(has_motive(clara, secret_affair_motive)),
    assertz(motive_type(secret_affair_motive, passion)).
scenario(no_phone_log) :- % helens alibi evidence is missing
    retractall(phone_log(study_phone_log)),
    retractall(records_presence(study_phone_log, _, _)),
    retractall(corroborated_by(_, study_phone_log)).
scenario(no_garden_sensor) :- % the evidence against Victor is missing
    retractall(sensor_log(garden_sensor_log)),
    retractall(records_no_presence(garden_sensor_log, _, _)).

% scaling: k extra guests (motive + alibi seen by clara) and k staff
scale(K) :-
    forall(between(1, K, I),
           ( atom_concat(guest, I, G),   atom_concat(guest_motive, I, M),
             atom_concat(st_guest, I, S), atom_concat(obs_clara_sees_guest, I, O),
             atom_concat(staff, I, W),   atom_concat(st_staff, I, SW),
             assertz(person(G)), assertz(has_motive(G, M)),
             assertz(motive_type(M, passion)),
             assertz(observation(O, clara, G, drawing_room, t2100)),
             assertz(statement(S, G, drawing_room, t2100)),
             assertz(corroborated_by(S, O)),
             assertz(person(W)), assertz(employed_by(W, dante)),
             assertz(statement(SW, W, kitchen, t2100)) )).

run_scenario(Name) :-
    scenario(Name), abolish_all_tables, answer_all.

% answer all ten cqs from scratch (tables are cleared)
all_cqs :- abolish_all_tables, forall(between(1, 10, N), answer(N, _)).

time_all_cqs(Runs, MeanMs) :-
    statistics(cputime, T0),
    forall(between(1, Runs, _), all_cqs),
    statistics(cputime, T1),
    MeanMs is (T1 - T0) * 1000 / Runs.
