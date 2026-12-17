---- MODULE LoginGuarded ----
\* 由 chart-to-tla.mjs 根据 login-guarded.mmd 生成。
\* 每个区域对应一个变量，每个状态转移标签对应一个动作。
\* 补入实际代码中的守卫条件和变量后，就以此文件为准。
\* statechart.mjs from-chart login-guarded.mmd 会保留并检查此文件，再将其与状态图比对。

VARIABLES session, wrongTries
vars == <<session, wrongTries>>

\* 区域：Session（会话）
sessionStates == {"Checking the password", "Signed in", "Signed out"}
\* 区域：Wrong tries（输错次数）
wrongTriesStates == {"1 wrong try", "2 wrong tries", "Locked out", "No wrong tries"}

TypeOK ==
    /\ session \in sessionStates
    /\ wrongTries \in wrongTriesStates

Init ==
    /\ session = "Signed out"
    /\ wrongTries = "No wrong tries"

\* 提交密码
YouSubmitAPassword ==
    /\ \/ (session = "Signed out" /\ ~(wrongTries = "Locked out") /\ session' = "Checking the password")
    /\ UNCHANGED <<wrongTries>>

\* 密码正确
ThePasswordIsRight ==
    /\ (session \in {"Checking the password"} \/ (wrongTries = "1 wrong try" /\ session = "Checking the password") \/ (wrongTries = "2 wrong tries" /\ session = "Checking the password"))
    /\ \/ (session = "Checking the password" /\ session' = "Signed in")
       \/ (session \notin {"Checking the password"} /\ UNCHANGED session)
    /\ \/ (wrongTries = "1 wrong try" /\ session = "Checking the password" /\ wrongTries' = "No wrong tries")
       \/ (wrongTries = "2 wrong tries" /\ session = "Checking the password" /\ wrongTries' = "No wrong tries")
       \/ (~((wrongTries = "1 wrong try" /\ session = "Checking the password") \/ (wrongTries = "2 wrong tries" /\ session = "Checking the password")) /\ UNCHANGED wrongTries)

\* 密码错误
ThePasswordIsWrong ==
    /\ (session \in {"Checking the password"} \/ (wrongTries = "No wrong tries" /\ session = "Checking the password") \/ (wrongTries = "1 wrong try" /\ session = "Checking the password") \/ (wrongTries = "2 wrong tries" /\ session = "Checking the password"))
    /\ \/ (session = "Checking the password" /\ session' = "Signed out")
       \/ (session \notin {"Checking the password"} /\ UNCHANGED session)
    /\ \/ (wrongTries = "No wrong tries" /\ session = "Checking the password" /\ wrongTries' = "1 wrong try")
       \/ (wrongTries = "1 wrong try" /\ session = "Checking the password" /\ wrongTries' = "2 wrong tries")
       \/ (wrongTries = "2 wrong tries" /\ session = "Checking the password" /\ wrongTries' = "Locked out")
       \/ (~((wrongTries = "No wrong tries" /\ session = "Checking the password") \/ (wrongTries = "1 wrong try" /\ session = "Checking the password") \/ (wrongTries = "2 wrong tries" /\ session = "Checking the password")) /\ UNCHANGED wrongTries)

\* 退出登录
YouSignOut ==
    /\ \/ (session = "Signed in" /\ session' = "Signed out")
    /\ UNCHANGED <<wrongTries>>

\* 经过 15 分钟
S15MinutesPass ==
    /\ \/ (wrongTries = "Locked out" /\ wrongTries' = "No wrong tries")
    /\ UNCHANGED <<session>>

Next == YouSubmitAPassword \/ ThePasswordIsRight \/ ThePasswordIsWrong \/ YouSignOut \/ S15MinutesPass

Spec == Init /\ [][Next]_vars

\* 被锁定的账户在解锁前不能登录。
SignedInWhileLocked == ~(session = "Signed in" /\ wrongTries = "Locked out")

====
