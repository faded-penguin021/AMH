package com.tideo.autobrightness.app.settings

import com.tideo.autobrightness.domain.brightness.BrightnessEngine
import kotlin.test.Test

/** Post-hoc probe: which curves does Apply accept but validate() change, and was the unchanged curve computable? */
class CurveAcceptProbeTest {
    private val luxes = listOf(0.0, 0.5, 1.0, 10.0, 20.0, 100.0, 1000.0, 1e5)

    private fun computable(s: AabSettings): Boolean {
        val e = BrightnessEngine(); val c = s.toBrightnessCurveConfig(); val t = s.toThresholdConfig()
        return c.form2A.isFinite() && c.form3A.isFinite() &&
            luxes.all { l -> e.mapLuxToBrightness(l, c).isFinite() && luxes.all { p -> e.dynamicThreshold(l, p, t).isFinite() } }
    }

    @Test
    fun probe() {
        var accepted = 0; var changedFine = 0; var changedBroken = 0; var keptBroken = 0
        val why = sortedMapOf<String, Int>()
        for (z1 in listOf(0, 1, 17, 35, 5000)) for (z2 in listOf(-5, 0, 1, 16, 383, 10_000, 200_000))
            for (a in listOf(-1.0, 0.0, 5.0, 28.7353)) for (b in listOf(-1f, 0.6759f, 8.8f, 100f)) for (o in listOf(-10, 0, 1, 9, 18)) {
                val s = AabSettings(zone1End = z1, zone2End = z2, form1A = a, form2B = b, form2C = o)
                if (SettingsValidator.validate(s).any { it.severity == Severity.CRITICAL }) continue
                accepted++
                val v = s.validate()
                val changed = listOf(v.zone1End != z1, v.zone2End != z2, v.form1A != a, v.form2B != b, v.form2C != o)
                val ok = computable(s)
                if (changed.any { it }) {
                    if (ok) changedFine++ else changedBroken++
                    if (ok) why.merge((if (z1 == 0) "z1=0 " else "") + (if (z2 < z1) "z2<z1" else ""), 1, Int::plus)
                } else if (!ok) keptBroken++
            }
        println("PROBE accepted=$accepted changed_but_computable=$changedFine $why changed_and_broken=$changedBroken kept_but_broken=$keptBroken")
    }
}
