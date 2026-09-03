$ErrorActionPreference = "Stop"

Write-Host "V38.1: nearest full-beam Laser collision_line selection..."

$roots=@((Get-Location).Path,$env:TEMP)|Select-Object -Unique
$vm=$null
foreach($root in $roots){
    if(-not $root -or -not(Test-Path $root)){continue}
    if(-not $vm){
        $vm=Get-ChildItem $root -Filter vm_builtins.c -File -Recurse -ErrorAction SilentlyContinue |
            Select-Object -First 1
    }
}
if(-not $vm){throw "V38.1 vm_builtins.c fehlt"}

$v=Get-Content -Raw $vm.FullName
$funcToken='static RValue builtin_collision_line('
$funcStart=$v.IndexOf($funcToken,[StringComparison]::Ordinal)
if($funcStart -lt 0){throw "V38.1 builtin_collision_line nicht gefunden"}
$funcNext=$v.IndexOf("`nstatic RValue ",$funcStart+$funcToken.Length,[StringComparison]::Ordinal)
if($funcNext -lt 0){$funcNext=$v.Length}
$body=$v.Substring($funcStart,$funcNext-$funcStart)

if($body.Contains('V381LASER: nearest full-beam')){
    Write-Host "V38.1 Laser-Patch bereits vorhanden."
    exit 0
}

$returnToken='return RValue_makeReal((GMLReal) resultId);'
$returnPos=$body.LastIndexOf($returnToken,[StringComparison]::Ordinal)
if($returnPos -lt 0){throw "V38.1 collision_line final return nicht gefunden"}

$patch=@'

    // V38.1 Downwell: collision_line historically returned the first matching
    // instance. Laser/Beam scripts need the nearest target along the complete
    // beam. Re-scan the requested target set and choose the smallest segment
    // entry parameter t in [0,1]. The regular result is retained if no nearer
    // full-beam candidate can be established.
    if (runner->dataWin != nullptr &&
        runner->dataWin->gen8.name != nullptr &&
        strcmp(runner->dataWin->gen8.name, "Downwell_v1_0_5") == 0 &&
        targetObjIndex != INSTANCE_NOONE) {

        const char* v381Caller = VM_getCallerName(ctx);
        bool v381LaserCaller = v381Caller != nullptr &&
            (strstr(v381Caller, "Laser") != nullptr ||
             strstr(v381Caller, "laser") != nullptr ||
             strstr(v381Caller, "Beam")  != nullptr ||
             strstr(v381Caller, "beam")  != nullptr);

        if (v381LaserCaller) {
            const int32_t v381OldResult = resultId;
            int32_t v381BestId = INSTANCE_NOONE;
            GMLReal v381BestT = 2.0;

            int32_t v381Base = Runner_pushInstancesForTarget(runner, targetObjIndex);
            int32_t v381End = (int32_t)arrlen(runner->instanceSnapshots);

            const GMLReal v381Dx = lx2 - lx1;
            const GMLReal v381Dy = ly2 - ly1;
            const GMLReal v381Eps = 0.0001;

            for (int32_t v381i = v381Base; v381i < v381End; v381i++) {
                Instance* v381Other = runner->instanceSnapshots[v381i];
                if (v381Other == nullptr || !v381Other->active) continue;
                if (notme && v381Other == self) continue;

                CollisionBBox v381Box;
                Collision_computeBBox(&v381Box, runner->dataWin, v381Other);
                if (!v381Box.valid) continue;

                GMLReal v381TMin = 0.0;
                GMLReal v381TMax = 1.0;

                // Slab test against the instance collision bounding box.
                if (fabs(v381Dx) < v381Eps) {
                    if (lx1 < v381Box.left || lx1 > v381Box.right) continue;
                } else {
                    GMLReal a = (v381Box.left  - lx1) / v381Dx;
                    GMLReal b = (v381Box.right - lx1) / v381Dx;
                    if (a > b) { GMLReal q=a; a=b; b=q; }
                    if (a > v381TMin) v381TMin=a;
                    if (b < v381TMax) v381TMax=b;
                    if (v381TMin > v381TMax) continue;
                }

                if (fabs(v381Dy) < v381Eps) {
                    if (ly1 < v381Box.top || ly1 > v381Box.bottom) continue;
                } else {
                    GMLReal a = (v381Box.top    - ly1) / v381Dy;
                    GMLReal b = (v381Box.bottom - ly1) / v381Dy;
                    if (a > b) { GMLReal q=a; a=b; b=q; }
                    if (a > v381TMin) v381TMin=a;
                    if (b < v381TMax) v381TMax=b;
                    if (v381TMin > v381TMax) continue;
                }

                if (v381TMin >= 0.0 && v381TMin <= 1.0 && v381TMin < v381BestT &&
                    Collision_lineOverlapsInstance(runner, v381Other, lx1, ly1, lx2, ly2)) {
                    v381BestT = v381TMin;
                    v381BestId = v381Other->instanceId;
                }
            }

            Runner_popInstanceSnapshot(runner, v381Base);

            if (v381BestId != INSTANCE_NOONE)
                resultId = v381BestId;

            static int32_t v381LaserLogCount = 0;
            if (v381LaserLogCount < 32 && v381BestId != INSTANCE_NOONE) {
                fprintf(stderr,
                    "V381LASER: nearest full-beam caller=%s target=%d old=%d new=%d t=%.4f line=(%.2f,%.2f)->(%.2f,%.2f)\n",
                    v381Caller, targetObjIndex, v381OldResult, resultId,
                    (double)v381BestT,
                    (double)lx1, (double)ly1, (double)lx2, (double)ly2);
                v381LaserLogCount++;
            }
        }
    }

'@

$body=$body.Insert($returnPos,$patch)
$v=$v.Substring(0,$funcStart)+$body+$v.Substring($funcNext)
[IO.File]::WriteAllText($vm.FullName,$v)

$check=Get-Content -Raw $vm.FullName
if(-not $check.Contains('V381LASER: nearest full-beam')){throw "V38.1 Marker fehlt"}
if(-not $check.Contains('strstr(v381Caller, "Laser")')){throw "V38.1 Laser caller guard fehlt"}
if(-not $check.Contains('strstr(v381Caller, "Beam")')){throw "V38.1 Beam caller guard fehlt"}
Write-Host "V38.1 Laser-Patch installiert und quellseitig verifiziert."
