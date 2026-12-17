---- MODULE DieHard ----
\* 《虎胆龙威 3》中的经典量水谜题：有一个 3 加仑的水壶、一个 5 加仑的水壶
\* 和一座喷泉。目标是让大水壶里恰好有 4 加仑水。
EXTENDS Naturals

VARIABLES big, small
vars == <<big, small>>

Min(m, n) == IF m < n THEN m ELSE n

TypeOK == small \in 0..3 /\ big \in 0..5

Init == big = 0 /\ small = 0

FillSmall == small' = 3 /\ big' = big
FillBig == big' = 5 /\ small' = small
EmptySmall == small' = 0 /\ big' = big
EmptyBig == big' = 0 /\ small' = small

SmallToBig ==
  /\ big' = Min(big + small, 5)
  /\ small' = small - (big' - big)

BigToSmall ==
  /\ small' = Min(big + small, 3)
  /\ big' = big - (small' - small)

Next ==
  \/ FillSmall \/ FillBig
  \/ EmptySmall \/ EmptyBig
  \/ SmallToBig \/ BigToSmall

Spec == Init /\ [][Next]_vars

\* 把谜题目标的反面写成一条应当被违反的规则：
\* TLC 给出的反例就是解法。
NotSolved == big # 4
====
