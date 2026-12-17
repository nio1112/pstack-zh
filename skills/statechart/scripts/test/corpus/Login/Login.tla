---- MODULE Login ----
\* 由 chart-to-tla.mjs 根据 login.mmd 生成。
\* 每个区域对应一个变量，每个状态转移标签对应一个动作。
\* 补入实际代码中的守卫条件和变量后，就以此文件为准。
\* statechart.mjs from-chart login.mmd 会保留并检查此文件，再将其与状态图比对。

VARIABLES main
vars == <<main>>

\* 区域：Main（主流程）
mainStates == {"Locked out", "Reset email sent", "Signed in", "Signed out", "Trying to sign in.Checking first try", "Trying to sign in.Checking last try", "Trying to sign in.Checking second try", "Trying to sign in.Wrong password, 1 try left", "Trying to sign in.Wrong password, 2 tries left"}

TypeOK ==
    /\ main \in mainStates

Init ==
    /\ main = "Signed out"

\* 密码正确
ThePasswordIsRight ==
    /\ \/ (main = "Trying to sign in.Checking first try" /\ main' = "Signed in")
       \/ (main = "Trying to sign in.Checking second try" /\ main' = "Signed in")
       \/ (main = "Trying to sign in.Checking last try" /\ main' = "Signed in")

\* 密码错误
ThePasswordIsWrong ==
    /\ \/ (main = "Trying to sign in.Checking first try" /\ main' = "Trying to sign in.Wrong password, 2 tries left")
       \/ (main = "Trying to sign in.Checking second try" /\ main' = "Trying to sign in.Wrong password, 1 try left")
       \/ (main = "Trying to sign in.Checking last try" /\ main' = "Locked out")

\* 提交密码
YouSubmitAPassword ==
    /\ \/ (main = "Trying to sign in.Wrong password, 2 tries left" /\ main' = "Trying to sign in.Checking second try")
       \/ (main = "Trying to sign in.Wrong password, 1 try left" /\ main' = "Trying to sign in.Checking last try")
       \/ (main = "Signed out" /\ main' = "Trying to sign in.Checking first try")

\* 点按“忘记密码”
YouTapForgotPassword ==
    /\ \/ (main = "Trying to sign in.Checking first try" /\ main' = "Reset email sent")
       \/ (main = "Trying to sign in.Wrong password, 2 tries left" /\ main' = "Reset email sent")
       \/ (main = "Trying to sign in.Checking second try" /\ main' = "Reset email sent")
       \/ (main = "Trying to sign in.Wrong password, 1 try left" /\ main' = "Reset email sent")
       \/ (main = "Trying to sign in.Checking last try" /\ main' = "Reset email sent")
       \/ (main = "Locked out" /\ main' = "Reset email sent")

\* 经过 15 分钟
S15MinutesPass ==
    /\ \/ (main = "Locked out" /\ main' = "Signed out")

\* 设置新密码
YouSetANewPassword ==
    /\ \/ (main = "Reset email sent" /\ main' = "Signed out")

\* 退出登录
YouSignOut ==
    /\ \/ (main = "Signed in" /\ main' = "Signed out")

Next == ThePasswordIsRight \/ ThePasswordIsWrong \/ YouSubmitAPassword \/ YouTapForgotPassword \/ S15MinutesPass \/ YouSetANewPassword \/ YouSignOut

Spec == Init /\ [][Next]_vars

====
