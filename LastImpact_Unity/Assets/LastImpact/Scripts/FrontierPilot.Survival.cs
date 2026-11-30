using UnityEngine;

namespace LastImpact.UnityPilot
{
    public sealed partial class FrontierPilot
    {
        private const float RoundDuration = 155;
        private static readonly Vector2 RingStart = new(0, 0);
        private static readonly Vector2 RingEnd = new(9, 12);
        private static readonly Vector3 DropPoint = new(9, 0, 12);
        private LineRenderer ring;
        private Transform supply;
        private float elapsed, health = 100;
        private bool survival, roundOver, supplied;
        private int phase;
        private Vector2 ringCenter;
        private float ringRadius;

        private void BeginSurvival()
        {
            survival = true;
            roundOver = supplied = false;
            elapsed = 0;
            health = 100;
            if (!ring)
            {
                ring = new GameObject("Zona segura").AddComponent<LineRenderer>();
                ring.transform.SetParent(transform, false);
                ring.positionCount = 64;
                ring.loop = true;
                ring.widthMultiplier = 0.22f;
                ring.sharedMaterial = ArenaMaterial;
                SetTint(ring.transform, new Color(0.18f, 0.80f, 1.0f));
            }
            ring.enabled = true;
            if (supply) supply.gameObject.SetActive(false);
            UpdateSurvival(0);
        }

        private void UpdateSurvival(float dt)
        {
            if (!survival || roundOver) return;
            elapsed = Mathf.Min(RoundDuration, elapsed + dt);
            phase = elapsed < 40 ? 1 : elapsed < 95 ? 2 : 3;
            float close = elapsed < 40 ? 0 : elapsed < 95
                ? Mathf.Lerp(0, 0.55f, (elapsed - 40) / 55)
                : Mathf.Lerp(0.55f, 1, Mathf.Clamp01((elapsed - 95) / 45));
            Vector2 center = Vector2.Lerp(RingStart, RingEnd, close);
            float radius = Mathf.Lerp(37, 7, close);
            if (center != ringCenter || !Mathf.Approximately(radius, ringRadius))
            {
                ringCenter = center;
                ringRadius = radius;
                for (int i = 0; i < ring.positionCount; i++)
                {
                    float angle = i * (Mathf.PI * 2 / ring.positionCount);
                    ring.SetPosition(i, new Vector3(center.x + radius * Mathf.Cos(angle), 0.18f,
                        center.y + radius * Mathf.Sin(angle)));
                }
            }

            if (!supplied && elapsed >= 45)
            {
                if (!supply)
                    supply = Cube("Airdrop", DropPoint, new Vector3(1.25f, 0.85f, 1.25f),
                        new Color(1f, 0.68f, 0.13f), false);
                supply.gameObject.SetActive(true);
                supply.position = DropPoint + Vector3.up * Mathf.Lerp(16, 0.45f, Mathf.Clamp01((elapsed - 45) / 7));
            }

            if (OutsideRing())
                health = Mathf.Max(0, health - dt * (phase == 1 ? 2.5f : phase == 2 ? 5f : 9f));
            roundOver = health <= 0 || elapsed >= RoundDuration;
        }

        private bool OutsideRing()
        {
            var position = body.position;
            return (new Vector2(position.x, position.z) - ringCenter).sqrMagnitude > ringRadius * ringRadius;
        }

        private bool SupplyInRange() => survival && !supplied && elapsed >= 52 && supply
            && Vector3.Distance(body.position, DropPoint) < 2.6f;

        private string SurvivalStatus()
        {
            if (roundOver)
                return health > 0 ? "Supervivencia completada · Usar para reiniciar" : "Eliminado por la zona · Usar para reiniciar";
            int seconds = Mathf.CeilToInt(RoundDuration - elapsed);
            string guide = OutsideRing() ? "  ¡FUERA!" : "";
            return $"Fase {phase}/3  ·  Vida {Mathf.CeilToInt(health)}  ·  {seconds / 60}:{seconds % 60:00}{guide}";
        }
    }
}
