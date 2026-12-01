' ============================================================
' Econometrics blog — reproduce every table in Posts 1 to 8
' Put this file in the same folder as blog_datasets.xlsx and run it.
' All data are simulated for teaching purposes.
' ============================================================

%path = @runpath
cd %path
%xl = "blog_datasets.xlsx"

wfcreate(wf=blog, page=p1) m 2015m01 2024m12

' ---------------- Post 1: Does ice cream drown people? ----------------
import(type=excel) %xl range="P1_icecream" @freq m 2015m01
equation eq1a.ls drown c icecream
equation eq1b.ls drown c icecream temp
equation eq1c.ls icecream c temp

' ---------------- Post 2: Two random walks ----------------
pagecreate(page=p2) u 1 200
import(type=excel) %xl range="P2_spurious" @freq u 1
equation eq2a.ls popcorn c goldfish
equation eq2b.ls d(popcorn) c d(goldfish)
popcorn.uroot(adf)        ' unit root test on each series
goldfish.uroot(adf)

' ---------------- Post 3: R-squared is not a report card ----------------
pagecreate(page=p3) u 1 40
import(type=excel) %xl range="P3_rsquared" @freq u 1
equation eq3a.ls score c hours
equation eq3b.ls score c hours shoe bmonth letters buswait
freeze(wald3) eq3b.wald c(3)=0, c(4)=0, c(5)=0, c(6)=0

' ---------------- Post 4: The noisy ruler ----------------
pagecreate(page=p4) u 1 150
import(type=excel) %xl range="P4_measurement" @freq u 1
equation eq4a.ls marks c sleep_tracker
equation eq4b.ls marks c sleep_self
scalar reliability = @var(sleep_tracker)/@var(sleep_self)

' ---------------- Post 5: When the errors fan out ----------------
pagecreate(page=p5) u 1 200
import(type=excel) %xl range="P5_hetero" @freq u 1
equation eq5a.ls food c income
freeze(white5a) eq5a.hettest(type=white)
equation eq5b.ls(cov=white) food c income
equation eq5c.ls log(food) c log(income)
freeze(white5c) eq5c.hettest(type=white)

' ---------------- Post 6: The monsoon dummy ----------------
pagecreate(page=p6) m 2015m01 2024m12
import(type=excel) %xl range="P6_monsoon" @freq m 2015m01
equation eq6a.ls umbrella c trend
equation eq6b.ls umbrella c trend monsoon may
' The dummy variable trap: the next line stops with a near singular matrix error
' equation eq6trap.ls umbrella c trend monsoon dry may
equation eq6c.ls umbrella trend monsoon dry may

' ---------------- Post 7: The day the rules changed ----------------
pagecreate(page=p7) m 2012m01 2021m12
import(type=excel) %xl range="P7_break" @freq m 2012m01
equation eq7a.ls digital c trend
freeze(chow7) eq7a.chow 2016m11
equation eq7b.ls digital c trend post post*(trend-59)

' ---------------- Post 8: Two friends who always arrive together ----------------
pagecreate(page=p8) u 1 60
import(type=excel) %xl range="P8_multicol" @freq u 1
equation eq8a.ls rent c builtup carpet
freeze(vif8) eq8a.varinf
freeze(wald8) eq8a.wald c(2)=0, c(3)=0
equation eq8b.ls rent c builtup
scalar corr_area = @cor(builtup, carpet)

' ================= Extra tests for Posts 1-8 =================
' Each block returns to the page of its post.

pageselect p1
freeze(reset1) eq1a.reset(1)
freeze(omit1) eq1a.testadd temp
equation eq1d.ls temp c icecream

pageselect p2
freeze(adf_popcorn) popcorn.uroot(adf, const)
freeze(adf_goldfish) goldfish.uroot(adf, const)
group g2 popcorn goldfish
freeze(eg2) g2.coint(method=eg)

pageselect p4
equation eq4f.ls sleep_self c sleep_roommate
eq4f.makeresids resid_fs
equation eq4iv.tsls marks c sleep_self @ sleep_roommate
equation eq4h.ls marks c sleep_self resid_fs
equation eq4rev.ls sleep_self c marks

pageselect p5
freeze(bpg5) eq5a.hettest(type=bpg)
freeze(glejser5) eq5a.hettest(type=glejser)
equation eq5w.ls food/income c 1/income
freeze(white5w) eq5w.hettest(type=white)
' Goldfeld-Quandt: sort by income, then compare the 80 poorest and 80 richest
' (see the post for the steps)

pageselect p6
freeze(wald6) eq6b.wald c(3)=0, c(4)=0
equation eq6s.ls umbrella c trend monsoon may monsoon*trend
equation eq6l.ls log(umbrella) c trend monsoon may

pageselect p7
freeze(qa7) eq7a.ubreak
freeze(cusum7) eq7a.rls(q)

pageselect p8
equation eq8c.ls rent c builtup+carpet
' Condition indices: open EQ8A, View -> Coefficient Diagnostics ->
' Coefficient Variance Decomposition

' ================= Part III: Unit Roots =================
' Part III, chapters 1-8

' ---------------- Chapter 1: The kite and the balloon ----------------
pagecreate(page=p9) u 1 200
import(type=excel) %xl range="P9_kite_balloon" @freq u 1
freeze(corr_kite) kite.correl(12)
freeze(corr_balloon) balloon.correl(12)
' Chapter 5 (KPSS) uses these two series as well
freeze(kpss_kite) kite.uroot(kpss, const)
freeze(kpss_balloon) balloon.uroot(kpss, const)
freeze(adf_kite) kite.uroot(adf, const)
freeze(adf_balloon) balloon.uroot(adf, const)

' ---------------- Chapter 2: Dickey-Fuller ----------------
pagecreate(page=p10) m 2005m01 2024m12
import(type=excel) %xl range="P10_dickey_fuller" @freq m 2005m01
freeze(df_exrate) exrate.uroot(adf, trend, lag=0)
freeze(df_infl) infl.uroot(adf, const, lag=0)

' ---------------- Chapter 3: Augmented Dickey-Fuller ----------------
pagecreate(page=p11) q 1995q1 2024q4
import(type=excel) %xl range="P11_adf" @freq q 1995q1
freeze(df0_lgdp) lgdp.uroot(adf, trend, lag=0)
freeze(adf_lgdp) lgdp.uroot(adf, trend, info=sic)
freeze(adf_dlgdp) lgdp.uroot(adf, const, dif=1, info=sic)
' Chapter 5 (KPSS) on the same series
freeze(kpss_lgdp) lgdp.uroot(kpss, trend)

' ---------------- Chapter 4: Phillips-Perron ----------------
pagecreate(page=p12) m 2005m01 2024m12
import(type=excel) %xl range="P12_phillips_perron" @freq m 2005m01
freeze(pp_spread) spread.uroot(pp, const)
freeze(adf_spread) spread.uroot(adf, const, info=sic)

' ---------------- Chapters 5 and 6: MYSTERY ----------------
pagecreate(page=p14) u 1 100
import(type=excel) %xl range="P14_mystery" @freq u 1
freeze(adf_mystery) mystery.uroot(adf, const, info=sic)
freeze(kpss_mystery) mystery.uroot(kpss, const)
freeze(dfgls_mystery) mystery.uroot(dfgls, const, info=sic)
freeze(np_mystery) mystery.uroot(np, const)

' ---------------- Chapter 7: Structural breaks ----------------
pagecreate(page=p15) a 1960 2023
import(type=excel) %xl range="P15_break" @freq a 1960
freeze(adf_lincome) lincome.uroot(adf, trend, info=sic)
' Zivot-Andrews / breakpoint test: open LINCOME and use
' View -> Unit Root Tests -> Breakpoint Unit Root Test
' (Trend and intercept, break in trend and intercept, innovational outlier,
'  minimize Dickey-Fuller t-statistic).

' ---------------- Chapter 8: Panel unit root tests ----------------
pagecreate(page=p16) u 1 600
import(type=excel) %xl range="P16_panel" @freq u 1
' Turn the stacked data into a dated panel (state x year).
' If this line stops with an error, use Proc -> Structure/Resize Current Page
' -> Dated Panel, with STATE as the cross-section ID and YEAR as the date.
pagestruct state @date(year)
freeze(panel_summary) infl.uroot(sum, const)
freeze(panel_hadri) infl.uroot(hadri, const)

' ================= Getting started and autocorrelation =================
' ---------------- Getting started 1: hypothesis testing ----------------
pagecreate(page=p0a) u 1 40
import(type=excel) %xl range="P0A_hypothesis" @freq u 1
freeze(stats0a) weight.stats
freeze(test0a) weight.teststat(mean=500)

' ---------------- Getting started 2: the idea of regression ----------------
pagecreate(page=p0b) u 1 200
import(type=excel) %xl range="P0B_regression" @freq u 1
equation eq0b.ls child c parent
equation eq0brev.ls parent c child
freeze(wald0b) eq0b.wald c(2)=1

' ---------------- Foundations 6: autocorrelation ----------------
pagecreate(page=p5b) m 2010m01 2024m12
import(type=excel) %xl range="P5B_autocorr" @freq m 2010m01
equation eq5ba.ls demand c temp
freeze(bg5b) eq5ba.auto(2)
eq5ba.makeresids res5b
freeze(corr5b) res5b.correl(8)
equation eq5bhac.ls(cov=hac) demand c temp
equation eq5brho.ls res5b res5b(-1)
scalar rho5b = eq5brho.@coefs(1)
equation eq5bco.ls (demand-rho5b*demand(-1)) c (temp-rho5b*temp(-1))
equation eq5bar.ls demand c temp ar(1)

' ================= Part IV: Long-run relationships =================
' ---------------- Part IV, Chapter 1: ARDL and the bounds test ----------------
pagecreate(page=p17) q 1995q1 2024q4
import(type=excel) %xl range="P17_ardl" @freq q 1995q1
freeze(adf17_lcons) lcons.uroot(adf, trend, info=sic)
freeze(adf17_linc) linc.uroot(adf, trend, info=sic)
freeze(adf17_rate) rate.uroot(adf, const, info=sic)
equation eq17.ardl(deplags=4, reglags=4) lcons linc rate
' Bounds test, long-run (levels) equation and ECM: open EQ17 and use
' View -> Coefficient Diagnostics -> Long Run Form and Bounds Test
' (and the Error Correction Form view). Menu names vary a little by version.
' The selected ARDL(2,1,0) as a plain OLS regression, for residual diagnostics:
smpl 1996q1 2024q4
equation eq17ls.ls lcons lcons(-1) lcons(-2) linc linc(-1) rate c
freeze(bg17) eq17ls.auto(2)
freeze(bp17) eq17ls.hettest(type=bpg)
freeze(cusum17) eq17ls.rls(q)
smpl @all

' ---------------- Part IV, Chapter 2: NARDL, rockets and feathers ----------------
pagecreate(page=p18) m 2005m01 2024m12
import(type=excel) %xl range="P18_nardl" @freq m 2005m01
' POS and NEG are already in the sheet. To build them yourself:
series dpos18 = 0
series dneg18 = 0
smpl @first+1 @last
dpos18 = @recode(d(loil)>0, d(loil), 0)
dneg18 = @recode(d(loil)<0, d(loil), 0)
smpl @all
series pos_check = @cumsum(dpos18)
series neg_check = @cumsum(dneg18)
freeze(adf18_petrol) lpetrol.uroot(adf, trend, info=sic)
freeze(adf18_oil) loil.uroot(adf, trend, info=sic)
smpl 2005m05 2024m12
equation eq18sym.ls d(lpetrol) c lpetrol(-1) loil(-1) d(lpetrol(-1)) d(loil)
equation eq18.ls d(lpetrol) c lpetrol(-1) pos(-1) neg(-1) d(lpetrol(-1)) d(pos) d(neg)
freeze(bounds18) eq18.wald c(2)=0, c(3)=0, c(4)=0
freeze(lrpos18) eq18.wald -c(3)/c(2)=0
freeze(lrneg18) eq18.wald -c(4)/c(2)=0
freeze(lrsym18) eq18.wald -c(3)/c(2)=-c(4)/c(2)
freeze(srsym18) eq18.wald c(6)=c(7)
freeze(bg18) eq18.auto(2)
freeze(bp18) eq18.hettest(type=bpg)
smpl @all
