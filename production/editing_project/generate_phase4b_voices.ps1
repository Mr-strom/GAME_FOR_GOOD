Add-Type -AssemblyName System.Runtime.WindowsRuntime
$null = [Windows.Media.SpeechSynthesis.SpeechSynthesizer, Windows.Media.SpeechSynthesis, ContentType=WindowsRuntime]
$null = [Windows.Storage.Streams.DataReader, Windows.Storage.Streams, ContentType=WindowsRuntime]

function Await-WinRT($op, [Type]$resultType) {
    $asTask = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
        $_.Name -eq 'AsTask' -and $_.IsGenericMethod -and $_.GetParameters().Count -eq 1
    })[0].MakeGenericMethod($resultType)
    $task = $asTask.Invoke($null, @($op))
    $task.Wait()
    return $task.Result
}

$outDir = "CityOfEchoes\game\assets\phase4b\voices"
New-Item -ItemType Directory -Path $outDir -Force | Out-Null

$synth = New-Object Windows.Media.SpeechSynthesis.SpeechSynthesizer
$voices = [Windows.Media.SpeechSynthesis.SpeechSynthesizer]::AllVoices

function Find-Voice([string]$substr) {
    foreach ($v in $voices) {
        if ($v.DisplayName -like "*$substr*") { return $v }
    }
    return $voices[0]
}

$heera = Find-Voice "Heera"
$ravi  = Find-Voice "Ravi"
$david = Find-Voice "David"

function Save-Line([string]$fileName, $voice, [string]$text) {
    $synth.Voice = $voice
    $stream = Await-WinRT ($synth.SynthesizeTextToStreamAsync($text)) ([Windows.Media.SpeechSynthesis.SpeechSynthesisStream])
    $size = [uint32]$stream.Size
    $reader = New-Object Windows.Storage.Streams.DataReader($stream.GetInputStreamAt(0))
    $null = Await-WinRT ($reader.LoadAsync($size)) ([uint32])
    $bytes = New-Object byte[] $size
    $reader.ReadBytes($bytes)
    [System.IO.File]::WriteAllBytes((Join-Path $outDir $fileName), $bytes)
    $reader.Dispose()
    $stream.Dispose()
    Write-Output ("WROTE: " + $fileName + " (" + $voice.DisplayName + ")")
}

Save-Line "fatima_greet.wav"    $heera "Officer, thank goodness someone from the Council is finally here. Every light rain floods the west curb. Check the residents' petition on the noticeboard."
Save-Line "fatima_drain.wav"    $heera "So you saw the rubble in the west drain yourself. That debris came straight from Bhalerao's work site."
Save-Line "nair_greet.wav"      $ravi  "Welcome to the Municipal Office. I approved the 1995 Ward 4 drainage blueprint for 450 millimeter culverts. The blueprint and File 409 are on my desk."
Save-Line "nair_decision.wav"   $ravi  "You have gathered the field evidence and confronted Bhalerao. Submit your formal Ward 4 ruling whenever you are ready."
Save-Line "bhalerao_greet.wav"  $david "Morning, junior officer. Our crew is working fast to finish Ward 4 before the rains. Unless you have engineering proof, do not slow us down."
Save-Line "bhalerao_confront.wav" $david "Wait, you pulled the blueprint and measured the site pipes? Fine. The 450 millimeter stock was delayed, so I used what was in the yard."
Save-Line "arjun_greet.wav"     $ravi  "People in Old Market remember who fixed the drains, and who rushed File 409 through accounts before the monsoon."
Save-Line "chaiwala_greet.wav"  $ravi  "Cutting chai, sahab? Fatima-ji was just talking to shopkeepers near the Sabzi Mandi noticeboard."
Save-Line "water_res_greet.wav" $heera "The public tap at Jal Kendra barely trickles in the morning, and the pipe near the base keeps leaking."
Save-Line "mechanic_greet.wav"  $ravi  "Welcome to Karigar Galli, sahab. If you follow this lane north past Neem Chowk, you will reach the big culvert yard."
Save-Line "clerk_greet.wav"     $ravi  "The Ward 4 records room is right to your left, and Chief Engineer Nair's office is on the right."

$synth.Dispose()
