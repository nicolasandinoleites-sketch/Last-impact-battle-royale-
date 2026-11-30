using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;

namespace LastImpact.UnityPilot
{
    public sealed partial class FrontierPilot : MonoBehaviour
    {
        public GameObject Operator;
        public GameObject Jetpack;
        public GameObject Transport;
        public GameObject Hoverbike;
        public GameObject[] Weapons;
        public Camera View;
        public Material ArenaMaterial;

        private static readonly string[] WeaponNames = { "Vanguard", "Ion", "Helix", "Nova", "Reaper" };
        private static readonly string[] Profiles = { "Bajo", "Medio", "Alto" };
        private static readonly Color[] WeaponColors =
        {
            new(0.10f, 0.60f, 0.85f), new(0.24f, 0.71f, 0.54f), new(0.62f, 0.46f, 0.90f),
            new(0.91f, 0.50f, 0.20f), new(0.87f, 0.30f, 0.36f)
        };
        private static readonly float[] WeaponYaw = { -90, 0, 0, 0, -90 };
        private const float GroundSpeed = 5.2f;
        private const float BikeSpeed = 13.5f;
        private readonly Vector3[] stations = new Vector3[5];
        private readonly int[] inventory = { -1, -1 };
        private CharacterController motor;
        private Transform body, jetpack, craft, parkedBike, riddenBike, heldWeapon;
        private Transform targets;
        private Transform[] outfits;
        private OperatorPose[] poses;
        private UniversalRenderPipelineAsset runtimePipeline, originalPipeline;
        private int profile, activeSlot, activeOutfit;
        private float yaw, pitch = 12, freeYaw, freePitch, lean, verticalSpeed, flightClock, step, nextShot;
        private float fps, fpsTime;
        private int fpsFrames;
        private bool mounted, falling, aboard;
        private string feedback = "";
        private float feedbackUntil;

        private void Awake()
        {
            originalPipeline = GraphicsSettings.currentRenderPipeline as UniversalRenderPipelineAsset;
            if (originalPipeline)
            {
                runtimePipeline = Instantiate(originalPipeline);
                QualitySettings.renderPipeline = runtimePipeline;
            }
            Application.runInBackground = true;
            Application.targetFrameRate = 30;
            QualitySettings.vSyncCount = 0;
            profile = Mathf.Clamp(PlayerPrefs.GetInt("LastImpact.Pilot.Graphics", 0), 0, 2);
            ApplyProfile();

            CreateArena();
            body = new GameObject("Avatar").transform;
            body.SetParent(transform, false);
            body.gameObject.layer = LayerMask.NameToLayer("Ignore Raycast");
            body.position = new Vector3(0, 0.05f, -16);
            motor = body.gameObject.AddComponent<CharacterController>();
            motor.height = 1.8f;
            motor.radius = 0.31f;
            motor.center = Vector3.up * 0.9f;
            motor.stepOffset = 0.31f;

            outfits = new[]
            {
                Fit(Operator, body, Vector3.zero, 1.78f, true, 0, "Operador original"),
                Fit(Operator, body, Vector3.zero, 1.78f, true, 0, "Operador variante")
            };
            poses = new[] { new OperatorPose(outfits[0]), new OperatorPose(outfits[1]) };
            SetTint(outfits[1], new Color(0.60f, 0.83f, 1.0f));
            outfits[1].gameObject.SetActive(false);
            jetpack = Fit(Jetpack, body, new Vector3(0, 0.82f, -0.31f), 0.67f, true, 90, "Mochila");
            jetpack.gameObject.SetActive(false);
            craft = Fit(Transport, transform, new Vector3(-28, 0.15f, -9), 13, false, 45, "Nave de despliegue", -15);
            parkedBike = Fit(Hoverbike, transform, new Vector3(8, 0.1f, -9), 2.48f, false, -135, "Moto estacionada");
            riddenBike = Fit(Hoverbike, body, new Vector3(0, 0.05f, 0), 2.48f, false, -135, "Moto en uso");
            riddenBike.gameObject.SetActive(false);
            UpdateCamera(true);
            smokeActive = SmokeRequested;
            if (smokeActive) StartCoroutine(RunPlayModeSmoke());
        }

        private void OnDestroy()
        {
            if (runtimePipeline && QualitySettings.renderPipeline == runtimePipeline)
                QualitySettings.renderPipeline = originalPipeline;
            if (runtimePipeline) Destroy(runtimePipeline);
        }

        private void CreateArena()
        {
            Cube("Pista", new Vector3(0, -0.41f, 0), new Vector3(104, 0.8f, 82), new Color(0.12f, 0.17f, 0.21f));
            Cube("Hangar", new Vector3(-29, 0, -9), new Vector3(22, 0.26f, 17), new Color(0.19f, 0.26f, 0.30f));
            Cube("Franja central", new Vector3(0, 0.007f, 2), new Vector3(0.22f, 0.015f, 38), new Color(0.58f, 0.76f, 0.81f), false);
            for (int i = 0; i < stations.Length; i++)
            {
                stations[i] = new Vector3((i - 2) * 3.2f, 0, -1.5f);
                Cube(WeaponNames[i] + " pedestal", stations[i] + 0.38f * Vector3.up, new Vector3(1.38f, 0.76f, 1.25f), WeaponColors[i]);
                Fit(Weapons[i], transform, stations[i] + 0.80f * Vector3.up, 1.15f, false, WeaponYaw[i] + 90, WeaponNames[i], i == 3 ? 26 : 0);
            }

            targets = new GameObject("Dianas").transform;
            targets.SetParent(transform, false);
            for (int i = -2; i <= 2; i++)
            {
                var target = Cube("Diana " + (i + 3), new Vector3(i * 3.2f, 1.6f, 18 + Mathf.Abs(i) * 2),
                    new Vector3(1.25f, 1.25f, 0.22f), new Color(0.97f, 0.55f, 0.14f));
                target.SetParent(targets, true);
            }
            for (int i = -1; i <= 1; i++)
            {
                Cube("Cobertura", new Vector3(i * 7, 0.76f, 8), new Vector3(2.5f, 1.52f, 0.5f), new Color(0.27f, 0.39f, 0.46f));
            }
            var wall = new Color(0.21f, 0.30f, 0.36f);
            Cube("Límite norte", new Vector3(0, 0.5f, 41), new Vector3(104, 1, 0.6f), wall);
            Cube("Límite sur", new Vector3(0, 0.5f, -41), new Vector3(104, 1, 0.6f), wall);
            Cube("Límite oeste", new Vector3(-52, 0.5f, 0), new Vector3(0.6f, 1, 82), wall);
            Cube("Límite este", new Vector3(52, 0.5f, 0), new Vector3(0.6f, 1, 82), wall);
        }

        private Transform Cube(string label, Vector3 position, Vector3 size, Color color, bool collision = true)
        {
            var box = GameObject.CreatePrimitive(PrimitiveType.Cube);
            box.name = label;
            box.transform.SetParent(transform, false);
            box.transform.position = position;
            box.transform.localScale = size;
            box.GetComponent<Renderer>().sharedMaterial = ArenaMaterial;
            SetTint(box.transform, color);
            if (!collision) box.GetComponent<Collider>().enabled = false;
            return box.transform;
        }

        private static void SetTint(Transform root, Color color)
        {
            var properties = new MaterialPropertyBlock();
            properties.SetColor("_BaseColor", color);
            foreach (Renderer renderer in root.GetComponentsInChildren<Renderer>(true))
                renderer.SetPropertyBlock(properties);
        }

        // Normalize imported Tripo meshes using the actual renderer bounds, including mesh parts and skin.
        private static Transform Fit(GameObject asset, Transform parent, Vector3 localPosition, float size, bool fitHeight, float yaw, string label, float pitch = 0)
        {
            var anchor = new GameObject(label).transform;
            anchor.SetParent(parent, false);
            var pivot = new GameObject("Orientación del GLB").transform;
            pivot.SetParent(anchor, false);
            pivot.localRotation = Quaternion.Euler(pitch, yaw, 0);
            var model = Instantiate(asset, pivot, false);
            foreach (var animation in model.GetComponentsInChildren<Animation>(true))
                animation.playAutomatically = false;
            foreach (var animator in model.GetComponentsInChildren<Animator>(true))
                animator.enabled = false;
            foreach (var collider in model.GetComponentsInChildren<Collider>(true))
                collider.enabled = false;
            var meshBounds = new Bounds();
            bool firstCorner = true;
            foreach (var renderer in model.GetComponentsInChildren<Renderer>(true))
            {
                var toAnchor = anchor.worldToLocalMatrix * renderer.localToWorldMatrix;
                var bounds = renderer.localBounds;
                for (int i = 0; i < 8; i++)
                {
                    var corner = new Vector3((i & 1) == 0 ? bounds.min.x : bounds.max.x,
                        (i & 2) == 0 ? bounds.min.y : bounds.max.y,
                        (i & 4) == 0 ? bounds.min.z : bounds.max.z);
                    Vector3 point = toAnchor.MultiplyPoint3x4(corner);
                    if (firstCorner)
                    {
                        meshBounds = new Bounds(point, Vector3.zero);
                        firstCorner = false;
                    }
                    else meshBounds.Encapsulate(point);
                }
            }
            pivot.localPosition = -new Vector3(meshBounds.center.x, meshBounds.min.y, meshBounds.center.z);
            var dimensions = meshBounds.size;
            float dimension = fitHeight ? dimensions.y : Mathf.Max(dimensions.x, dimensions.z);
            anchor.localScale = Vector3.one * (size / Mathf.Max(0.001f, dimension));
            anchor.localPosition = localPosition;
            return anchor;
        }

        private void Update()
        {
            float dt = Time.deltaTime;
            if (!smokeActive) PollControls();
            UpdateSurvival(dt);
            if (roundOver) return;
            if (aboard)
            {
                flightClock += dt;
                craft.position = new Vector3(-1, 28, -28 + flightClock * 7);
                body.position = craft.position + new Vector3(0, 1.1f, 0);
                if (flightClock > 6.5f) JumpFromCraft();
            }
            else
            {
                Move(dt);
                if (!falling && firePressed) Shoot();
            }

            fpsFrames++;
            fpsTime += Time.unscaledDeltaTime;
            if (fpsTime >= 0.5f)
            {
                fps = fpsFrames / fpsTime;
                fpsFrames = 0;
                fpsTime = 0;
            }
        }

        private void LateUpdate() => UpdateCamera(false);

        private void Move(float dt)
        {
            body.rotation = Quaternion.Euler(0, yaw, 0);
            var input = Vector2.ClampMagnitude(motion, 1);
            var direction = body.forward * input.y + body.right * input.x;
            if (falling)
                verticalSpeed = Mathf.MoveTowards(verticalSpeed, -7.0f, dt * 8);
            else
                verticalSpeed = motor.isGrounded ? -2.0f : verticalSpeed - 18 * dt;
            motor.Move((direction * (mounted ? BikeSpeed : GroundSpeed) + Vector3.up * verticalSpeed) * dt);

            if (falling && motor.isGrounded)
            {
                falling = false;
                jetpack.gameObject.SetActive(false);
                craft.position = new Vector3(-28, 0.15f, -9);
                BeginSurvival();
                Notice("Aterrizaje completado");
            }

            step += dt * (input.magnitude * 10 + 1);
            float bob = motor.isGrounded && !mounted ? Mathf.Sin(step) * input.magnitude * 0.035f : 0;
            outfits[activeOutfit].localPosition = new Vector3(0, (mounted ? 0.56f : 0) + bob, mounted ? -0.13f : 0);
            outfits[activeOutfit].localRotation = Quaternion.Euler(mounted ? 11 : falling ? -12 : 0, 0, -lean * 9 + bob * 28);
            poses[activeOutfit].Update(dt, step, input.magnitude, mounted, falling, aimHeld);
        }

        private void UpdateCamera(bool snap)
        {
            float dt = Time.deltaTime;
            if (!freeLook)
            {
                freeYaw = Mathf.MoveTowards(freeYaw, 0, dt * 330);
                freePitch = Mathf.MoveTowards(freePitch, 0, dt * 250);
            }
            float desiredLean = mounted || falling || aboard ? 0 : leanInput;
            lean = Mathf.MoveTowards(lean, desiredLean, dt * 8);
            var orbit = Quaternion.Euler(Mathf.Clamp(pitch + freePitch, -24, 68), yaw + freeYaw, 0);
            Vector3 focus = body.position + Vector3.up * (mounted ? 2 : 1.57f) + orbit * Vector3.right * (lean * 0.45f);
            Vector3 offset = orbit * new Vector3(0, 0.2f, aimHeld && !mounted ? -2.15f : -4.8f);
            float distance = offset.magnitude;
            if (!aboard && Physics.SphereCast(focus, 0.19f, offset.normalized, out RaycastHit hit, distance, Physics.DefaultRaycastLayers, QueryTriggerInteraction.Ignore))
                offset = offset.normalized * Mathf.Max(0.25f, hit.distance - 0.12f);
            Vector3 position = focus + offset;
            View.transform.position = snap ? position : Vector3.Lerp(View.transform.position, position, 1 - Mathf.Exp(-24 * dt));
            View.transform.rotation = orbit * Quaternion.Euler(0, 0, -lean * 8);
            View.fieldOfView = Mathf.Lerp(View.fieldOfView, aimHeld && !mounted ? 48 : 62, Mathf.Clamp01(dt * 14));
        }

        private void ApplyLook(Vector2 delta)
        {
            if (freeLook)
            {
                freeYaw = Mathf.Clamp(freeYaw + delta.x, -165, 165);
                freePitch = Mathf.Clamp(freePitch - delta.y, -40, 40);
            }
            else
            {
                yaw = Mathf.Repeat(yaw + delta.x, 360);
                pitch = Mathf.Clamp(pitch - delta.y, -24, 68);
            }
        }

        private void Interact()
        {
            if (aboard) { JumpFromCraft(); return; }
            if (roundOver)
            {
                survival = roundOver = false;
                ring.enabled = false;
                if (supply) supply.gameObject.SetActive(false);
                if (mounted) ToggleBike();
                body.position = new Vector3(0, 0.05f, -16);
                inventory[0] = inventory[1] = -1;
                activeSlot = 0;
                DisplayWeapon();
                StartFlight();
                return;
            }
            if (falling) return;
            if (!mounted && SupplyInRange())
            {
                supplied = true;
                supply.gameObject.SetActive(false);
                health = Mathf.Min(100, health + 40);
                EquipWeapon(4);
                Notice("Airdrop: Reaper y curación");
                return;
            }
            if (mounted || Vector3.Distance(body.position, parkedBike.position) < 3.1f)
            {
                ToggleBike();
                return;
            }

            int index = NearestWeapon();
            if (index < 0) return;
            EquipWeapon(index);
        }

        private void EquipWeapon(int index)
        {
            int existingSlot = System.Array.IndexOf(inventory, index);
            if (existingSlot >= 0)
                activeSlot = existingSlot;
            else
            {
                if (inventory[0] < 0) activeSlot = 0;
                else if (inventory[1] < 0) activeSlot = 1;
                inventory[activeSlot] = index;
            }
            DisplayWeapon();
            Notice("Equipada: " + WeaponNames[index]);
        }

        private int NearestWeapon()
        {
            int candidate = -1;
            float range = 2.45f;
            for (int i = 0; i < stations.Length; i++)
            {
                float distance = Vector3.Distance(body.position, stations[i]);
                if (distance >= range) continue;
                candidate = i;
                range = distance;
            }
            return candidate;
        }

        private void DisplayWeapon()
        {
            if (heldWeapon)
            {
                heldWeapon.gameObject.SetActive(false);
                Destroy(heldWeapon.gameObject);
            }
            int item = inventory[activeSlot];
            heldWeapon = item < 0 ? null : Fit(Weapons[item], body, new Vector3(0.35f, 0.92f, 0.39f), 0.74f, false, WeaponYaw[item], WeaponNames[item], item == 3 ? 26 : 0);
            if (heldWeapon) heldWeapon.gameObject.SetActive(!mounted && !aboard);
        }

        private void SwitchWeapon()
        {
            activeSlot = 1 - activeSlot;
            DisplayWeapon();
        }

        private void ToggleBike()
        {
            mounted = !mounted;
            if (!mounted) parkedBike.SetPositionAndRotation(body.position + body.right * 1.25f, body.rotation);
            parkedBike.gameObject.SetActive(!mounted);
            riddenBike.gameObject.SetActive(mounted);
            if (heldWeapon) heldWeapon.gameObject.SetActive(!mounted);
            Notice(mounted ? "Moto activada" : "Moto estacionada");
        }

        private void StartFlight()
        {
            if (aboard || falling || mounted || survival) return;
            flightClock = 0;
            aboard = true;
            motor.enabled = false;
            outfits[activeOutfit].gameObject.SetActive(false);
            if (heldWeapon) heldWeapon.gameObject.SetActive(false);
            Notice("Pulsa Usar para saltar");
        }

        private void JumpFromCraft()
        {
            aboard = false;
            falling = true;
            verticalSpeed = -2.0f;
            body.position = craft.position + new Vector3(0, -2.2f, -0.8f);
            motor.enabled = true;
            outfits[activeOutfit].gameObject.SetActive(true);
            jetpack.gameObject.SetActive(true);
            if (heldWeapon) heldWeapon.gameObject.SetActive(true);
            Notice("Despliegue con mochila");
        }

        private void SwitchOutfit()
        {
            if (aboard) return;
            outfits[activeOutfit].gameObject.SetActive(false);
            activeOutfit = 1 - activeOutfit;
            outfits[activeOutfit].gameObject.SetActive(true);
            Notice(activeOutfit == 0 ? "Operador original" : "Operador variante");
        }

        private void Shoot()
        {
            if (mounted || freeLook || inventory[activeSlot] < 0 || Time.time < nextShot) return;
            nextShot = Time.time + 0.18f;
            if (!Physics.Raycast(View.ViewportPointToRay(new Vector3(0.5f, 0.5f, 0)), out RaycastHit hit, 100,
                    Physics.DefaultRaycastLayers, QueryTriggerInteraction.Ignore)) return;
            if (hit.transform.parent != targets) return;
            SetTint(hit.transform, new Color(0.27f, 0.86f, 0.67f));
            Notice("Diana acertada");
        }

        private void CycleProfile()
        {
            profile = (profile + 1) % Profiles.Length;
            PlayerPrefs.SetInt("LastImpact.Pilot.Graphics", profile);
            PlayerPrefs.Save();
            ApplyProfile();
        }

        private void ApplyProfile()
        {
            Application.targetFrameRate = profile == 2 ? 60 : 30;
            if (!runtimePipeline) return;
            runtimePipeline.renderScale = profile == 0 ? 0.72f : profile == 1 ? 0.86f : 1.0f;
            runtimePipeline.shadowDistance = profile == 0 ? 0 : profile == 1 ? 25 : 48;
            runtimePipeline.msaaSampleCount = profile == 2 ? 2 : 1;
        }

        private void Notice(string message)
        {
            feedback = message;
            feedbackUntil = Time.unscaledTime + 2.2f;
        }
    }
}
