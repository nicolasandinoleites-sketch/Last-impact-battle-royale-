using System;
using System.Collections;
using UnityEngine;

namespace LastImpact.UnityPilot
{
    public sealed partial class FrontierPilot
    {
        [SerializeField] private bool runPlayModeSmoke;

        private bool smokeActive;

        private bool SmokeRequested => runPlayModeSmoke || Array.Exists(
            Environment.GetCommandLineArgs(), argument => argument == "-lastImpactSmoke");

        private IEnumerator RunPlayModeSmoke()
        {
            yield return null;
            StartFlight();
            yield return null;
            if (!CheckSmoke(aboard && !motor.enabled, "embarque")) yield break;
            Interact();
            if (!CheckSmoke(falling && jetpack.gameObject.activeSelf && motor.enabled, "salto y mochila")) yield break;

            float deadline = Time.realtimeSinceStartup + 15f;
            while (falling && Time.realtimeSinceStartup < deadline) yield return null;
            if (!CheckSmoke(survival && !falling && motor.isGrounded && !jetpack.gameObject.activeSelf,
                    "aterrizaje y comienzo de ronda")) yield break;

            RelocateSmoke(new Vector3(-46, 0.06f, -36));
            yield return new WaitForSeconds(0.3f);
            if (!CheckSmoke(OutsideRing() && health < 100 && health > 0, "daño fuera de zona")) yield break;

            RelocateSmoke(DropPoint + Vector3.up * 0.06f);
            elapsed = 46;
            yield return null;
            yield return null;
            if (!CheckSmoke(supply && supply.gameObject.activeSelf && !SupplyInRange(), "airdrop en descenso")) yield break;

            elapsed = 53;
            yield return null;
            yield return null;
            float previousHealth = health;
            Interact();
            if (!CheckSmoke(supplied && !supply.gameObject.activeSelf && inventory[activeSlot] == 4 &&
                    health > previousHealth, "botín Reaper y curación")) yield break;

            elapsed = RoundDuration - 0.02f;
            deadline = Time.realtimeSinceStartup + 2f;
            while (!roundOver && Time.realtimeSinceStartup < deadline) yield return null;
            if (!CheckSmoke(roundOver && health > 0 && phase == 3, "fin de ronda en fase final")) yield break;
            Interact();
            if (!CheckSmoke(aboard && !survival && !roundOver && inventory[0] < 0 && inventory[1] < 0,
                    "reinicio y limpieza de inventario")) yield break;
            Debug.Log("[LAST IMPACT SMOKE] PASS");
            if (!Application.isEditor) Application.Quit(0);
        }

        private void RelocateSmoke(Vector3 position)
        {
            motor.enabled = false;
            body.position = position;
            motor.enabled = true;
        }

        private static bool CheckSmoke(bool passed, string step)
        {
            if (passed)
                Debug.Log("[LAST IMPACT SMOKE] OK · " + step);
            else
            {
                Debug.LogError("[LAST IMPACT SMOKE] FAIL · " + step);
                if (!Application.isEditor) Application.Quit(1);
            }
            return passed;
        }
    }
}
