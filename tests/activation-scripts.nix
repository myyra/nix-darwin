{ config, lib, ... }:

{
  system.activationScripts.checks.text = lib.mkForce "echo checks";
  system.activationScripts.preActivation.text = lib.mkForce "echo hook preActivation";
  system.activationScripts.createRun.text = lib.mkForce "";
  system.activationScripts.extraActivation.text = "echo hook extraActivation";
  system.activationScripts.postActivation.text = "echo hook postActivation";

  test = ''
    countHooks() {
      awk '/echo hook / { sub(/^[[:space:]]+/, ""); print ++i " => " $0 }' "$2" | grep "$1"
    }

    echo checking activation hooks in /activate >&2
    countHooks "1 => echo hook preActivation" ${config.out}/activate
    countHooks "2 => echo hook extraActivation" ${config.out}/activate
    countHooks "3 => echo hook postActivation" ${config.out}/activate

    cp ${config.out}/activate ./activate
    cp ${config.out}/activate-check ./activate-check
    chmod u+w ./activate
    substituteInPlace ./activate \
      --replace-fail 'if [[ $(id -u) -ne 0 ]]; then' 'if false; then' \
      --replace-fail 'echo hook extraActivation' 'exit 99'
    checkOutput=$(./activate-check 2>&1)
    test "$checkOutput" = "$(printf 'checks\nok')"

    activationStatus=0
    activationOutput=$(./activate 2>&1) || activationStatus=$?
    test "$activationStatus" -eq 99
    test "$activationOutput" = "$(printf 'hook preActivation\nchecks')"
  '';
}
