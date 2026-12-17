----------------------------- MODULE Retry -----------------------------
EXTENDS Naturals

\* 单个作业、稳定且唯一的业务键、两次尝试，执行效果持久保留。
\* 发送方可能在消息送达前或回复丢失后重启。
CONSTANT Mode
ASSUME Mode \in {"Before", "After", "Receiver"}
VARIABLES phase, attempt, recorded, effects
vars == <<phase, attempt, recorded, effects>>

Init == /\ phase = "Ready"
        /\ attempt = 0
        /\ recorded = FALSE
        /\ effects = 0

BeginAttempt ==
    /\ phase = "Ready" /\ ~recorded /\ attempt < 2
    /\ phase' = "Send"
    /\ attempt' = attempt + 1
    /\ recorded' = (Mode = "Before")
    /\ UNCHANGED effects

ReceiverApplies ==
    /\ phase = "Send"
    /\ phase' = "AwaitAck"
    \* 在 Receiver 模式下，检查业务键和产生效果是同一个原子步骤。
    /\ effects' = IF Mode = "Receiver" /\ effects > 0 THEN effects ELSE effects + 1
    /\ UNCHANGED <<attempt, recorded>>

ReceiveAck ==
    /\ phase = "AwaitAck"
    /\ phase' = "Done"
    /\ recorded' = TRUE
    /\ UNCHANGED <<attempt, effects>>

Restart ==
    /\ phase \in {"Send", "AwaitAck"}
    /\ phase' = IF attempt = 2 THEN "Unknown" ELSE "Ready"
    /\ UNCHANGED <<attempt, recorded, effects>>

SkipRecorded ==
    /\ phase = "Ready" /\ recorded
    /\ phase' = "Done"
    /\ UNCHANGED <<attempt, recorded, effects>>

Stop == /\ phase \in {"Done", "Unknown"} /\ UNCHANGED vars
Next == BeginAttempt \/ ReceiverApplies \/ ReceiveAck \/ Restart \/ SkipRecorded \/ Stop
Spec == Init /\ [][Next]_vars

AtMostOnce == effects <= 1
NoFalseSuccess == (phase = "Done") => effects > 0
=============================================================================
