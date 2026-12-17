---- MODULE MediaPlayer ----
\* 由 chart-to-tla.mjs 根据 media-player-fixed.mmd 生成。
\* 每个区域对应一个变量，每个状态转移标签对应一个动作。
\* 补入实际代码中的守卫条件和变量后，就以此文件为准。
\* statechart.mjs from-chart media-player-fixed.mmd 会保留并检查此文件，再将其与状态图比对。

VARIABLES playback, volume
vars == <<playback, volume>>

\* 区域：Playback（播放）
playbackStates == {"Buffering", "Paused", "Playing", "Stopped"}
\* 区域：Volume（音量）
volumeStates == {"Loud", "Muted", "Normal volume"}

TypeOK ==
    /\ playback \in playbackStates
    /\ volume \in volumeStates

Init ==
    /\ playback = "Stopped"
    /\ volume = "Normal volume"

\* 按下播放键
YouPressPlay ==
    /\ \/ (playback = "Stopped" /\ playback' = "Buffering")
       \/ (playback = "Paused" /\ playback' = "Playing")
    /\ UNCHANGED <<volume>>

\* 收到足够的数据
EnoughDataArrives ==
    /\ \/ (playback = "Buffering" /\ playback' = "Playing")
    /\ UNCHANGED <<volume>>

\* 网络变慢
TheNetworkSlows ==
    /\ \/ (playback = "Playing" /\ playback' = "Buffering")
    /\ UNCHANGED <<volume>>

\* 按下暂停键
YouPressPause ==
    /\ \/ (playback = "Playing" /\ playback' = "Paused")
    /\ UNCHANGED <<volume>>

\* 有电话打进来
ACallComesIn ==
    /\ (playback \in {"Playing"} \/ volume \in {"Normal volume", "Loud"})
    /\ \/ (playback = "Playing" /\ playback' = "Paused")
       \/ (playback \notin {"Playing"} /\ UNCHANGED playback)
    /\ \/ (volume = "Normal volume" /\ volume' = "Muted")
       \/ (volume = "Loud" /\ volume' = "Muted")
       \/ (volume \notin {"Normal volume", "Loud"} /\ UNCHANGED volume)

\* 当前曲目播放结束
TheTrackEnds ==
    /\ (playback \in {"Playing"} \/ volume \in {"Loud"})
    /\ \/ (playback = "Playing" /\ playback' = "Stopped")
       \/ (playback \notin {"Playing"} /\ UNCHANGED playback)
    /\ \/ (volume = "Loud" /\ volume' = "Normal volume")
       \/ (volume \notin {"Loud"} /\ UNCHANGED volume)

\* 按下停止键
YouPressStop ==
    /\ (playback \in {"Playing", "Paused", "Buffering"} \/ volume \in {"Loud"})
    /\ \/ (playback = "Playing" /\ playback' = "Stopped")
       \/ (playback = "Paused" /\ playback' = "Stopped")
       \/ (playback = "Buffering" /\ playback' = "Stopped")
       \/ (playback \notin {"Playing", "Paused", "Buffering"} /\ UNCHANGED playback)
    /\ \/ (volume = "Loud" /\ volume' = "Normal volume")
       \/ (volume \notin {"Loud"} /\ UNCHANGED volume)

\* 调高音量
YouTurnItUp ==
    /\ \/ (volume = "Normal volume" /\ volume' = "Loud")
    /\ UNCHANGED <<playback>>

\* 调低音量
YouTurnItDown ==
    /\ \/ (volume = "Loud" /\ volume' = "Normal volume")
    /\ UNCHANGED <<playback>>

\* 按下静音键
YouPressMute ==
    /\ \/ (volume = "Normal volume" /\ volume' = "Muted")
       \/ (volume = "Loud" /\ volume' = "Muted")
       \/ (volume = "Muted" /\ volume' = "Normal volume")
    /\ UNCHANGED <<playback>>

\* 通话结束
TheCallEnds ==
    /\ \/ (volume = "Muted" /\ volume' = "Normal volume")
    /\ UNCHANGED <<playback>>

Next == YouPressPlay \/ EnoughDataArrives \/ TheNetworkSlows \/ YouPressPause \/ ACallComesIn \/ TheTrackEnds \/ YouPressStop \/ YouTurnItUp \/ YouTurnItDown \/ YouPressMute \/ TheCallEnds

Spec == Init /\ [][Next]_vars

\* 播放器最终会停止播放。
EventuallyStops == <>(playback = "Stopped")

\* 未播放任何内容时，音量始终不超过安全上限。
LoudWhenStopped == ~(playback = "Stopped" /\ volume = "Loud")

====
