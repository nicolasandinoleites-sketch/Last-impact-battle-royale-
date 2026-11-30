using UnityEngine;

namespace LastImpact.UnityPilot
{
    public sealed partial class FrontierPilot
    {
        private enum Action
        {
            None, Move, Look, Free, Aim, Left, Right, Fire, Use, Swap, Outfit, Flight, Graphics
        }

        private static readonly Action[] Buttons =
        {
            Action.Use, Action.Fire, Action.Aim, Action.Free, Action.Left, Action.Right,
            Action.Swap, Action.Outfit, Action.Flight, Action.Graphics
        };

        private readonly System.Collections.Generic.Dictionary<int, Action> fingers = new();
        private Vector2 motion, moveOrigin;
        private bool aimHeld, freeLook, firePressed;
        private float leanInput;
        private GUIStyle textStyle, buttonStyle, leftAlignStyle, crosshairStyle;

        private static float Unit => Mathf.Max(0.55f, Mathf.Min(Screen.height / 500f, Screen.width / 850f));

        private void PollControls()
        {
            if (!Application.isMobilePlatform)
            {
                if (Input.GetKeyDown(KeyCode.Escape)) Cursor.lockState = CursorLockMode.None;
                if (Input.GetMouseButtonDown(0)) Cursor.lockState = CursorLockMode.Locked;
                motion = new Vector2(
                    (Input.GetKey(KeyCode.D) ? 1 : 0) - (Input.GetKey(KeyCode.A) ? 1 : 0),
                    (Input.GetKey(KeyCode.W) ? 1 : 0) - (Input.GetKey(KeyCode.S) ? 1 : 0));
                freeLook = Input.GetKey(KeyCode.LeftAlt);
                aimHeld = Input.GetMouseButton(1);
                firePressed = Input.GetMouseButton(0) && Cursor.lockState == CursorLockMode.Locked;
                leanInput = (Input.GetKey(KeyCode.C) ? 1 : 0) - (Input.GetKey(KeyCode.Z) ? 1 : 0);
                if (Cursor.lockState == CursorLockMode.Locked)
                    ApplyLook(new Vector2(Input.GetAxisRaw("Mouse X"), Input.GetAxisRaw("Mouse Y")) * 3f);
                if (Input.GetKeyDown(KeyCode.E)) Interact();
                if (Input.GetKeyDown(KeyCode.Q)) SwitchWeapon();
                if (Input.GetKeyDown(KeyCode.V)) SwitchOutfit();
                if (Input.GetKeyDown(KeyCode.T)) StartFlight();
                if (Input.GetKeyDown(KeyCode.G)) CycleProfile();
                return;
            }

            motion = Vector2.zero;
            aimHeld = freeLook = firePressed = false;
            leanInput = 0;
            var look = Vector2.zero;
            for (int i = 0; i < Input.touchCount; i++)
            {
                var touch = Input.GetTouch(i);
                if (touch.phase is TouchPhase.Canceled or TouchPhase.Ended)
                {
                    fingers.Remove(touch.fingerId);
                    continue;
                }

                Vector2 point = new(touch.position.x, Screen.height - touch.position.y);
                if (touch.phase == TouchPhase.Began)
                {
                    Action selected = FindAction(point);
                    if ((selected is Action.Move or Action.Look) && fingers.ContainsValue(selected)) selected = Action.None;
                    fingers[touch.fingerId] = selected;
                    if (selected == Action.Move) moveOrigin = point;
                    RunAction(selected);
                }
                if (!fingers.TryGetValue(touch.fingerId, out Action action)) continue;
                switch (action)
                {
                    case Action.Move:
                        Vector2 delta = point - moveOrigin;
                        motion = Vector2.ClampMagnitude(new Vector2(delta.x, -delta.y) / (55 * Unit), 1);
                        break;
                    case Action.Look: look += touch.deltaPosition; break;
                    case Action.Free:
                        freeLook = true;
                        look += touch.deltaPosition;
                        break;
                    case Action.Aim:
                        aimHeld = true;
                        look += touch.deltaPosition;
                        break;
                    case Action.Fire:
                        firePressed = true;
                        look += touch.deltaPosition;
                        break;
                    case Action.Left: leanInput--; break;
                    case Action.Right: leanInput++; break;
                }
            }
            if (Input.touchCount == 0) fingers.Clear();
            ApplyLook(look * (0.19f / Unit));
        }

        private void RunAction(Action action)
        {
            switch (action)
            {
                case Action.Use: Interact(); break;
                case Action.Swap: SwitchWeapon(); break;
                case Action.Outfit: SwitchOutfit(); break;
                case Action.Flight: StartFlight(); break;
                case Action.Graphics: CycleProfile(); break;
            }
        }

        private static Action FindAction(Vector2 point)
        {
            foreach (var action in Buttons)
            {
                if (ButtonRect(action).Contains(point)) return action;
            }
            return point.x < Screen.width * 0.43f ? Action.Move : Action.Look;
        }

        private static Rect ButtonRect(Action action)
        {
            var safe = Screen.safeArea;
            float right = safe.xMax, top = Screen.height - safe.yMax, bottom = Screen.height - safe.yMin, u = Unit;
            return action switch
            {
                Action.Fire => new Rect(right - 94 * u, bottom - 110 * u, 79 * u, 83 * u),
                Action.Aim => new Rect(right - 188 * u, bottom - 110 * u, 83 * u, 51 * u),
                Action.Use => new Rect(right - 279 * u, bottom - 110 * u, 83 * u, 51 * u),
                Action.Swap => new Rect(right - 188 * u, bottom - 52 * u, 83 * u, 36 * u),
                Action.Free => new Rect(right - 115 * u, bottom - 210 * u, 100 * u, 57 * u),
                Action.Left => new Rect(right - 226 * u, bottom - 210 * u, 47 * u, 51 * u),
                Action.Right => new Rect(right - 174 * u, bottom - 210 * u, 47 * u, 51 * u),
                Action.Outfit => new Rect(right - 115 * u, top + 60 * u, 100 * u, 37 * u),
                Action.Flight => new Rect(right - 226 * u, top + 60 * u, 100 * u, 37 * u),
                _ => new Rect(right - 130 * u, top + 12 * u, 115 * u, 38 * u)
            };
        }

        private void OnGUI()
        {
            if (!body) return;
            float u = Unit;
            if (textStyle == null)
            {
                textStyle = new GUIStyle(GUI.skin.label) { alignment = TextAnchor.MiddleCenter };
                buttonStyle = new GUIStyle(GUI.skin.box) { alignment = TextAnchor.MiddleCenter };
                leftAlignStyle = new GUIStyle(GUI.skin.label) { alignment = TextAnchor.MiddleLeft };
                crosshairStyle = new GUIStyle(GUI.skin.label) { alignment = TextAnchor.MiddleCenter, fontStyle = FontStyle.Bold };
            }
            textStyle.fontSize = buttonStyle.fontSize = leftAlignStyle.fontSize = Mathf.RoundToInt(18 * u);
            crosshairStyle.fontSize = Mathf.RoundToInt(22 * u);
            var safe = Screen.safeArea;
            float top = Screen.height - safe.yMax;
            string SlotLabel(int slot) => inventory[slot] < 0 ? "Vacía" : WeaponNames[inventory[slot]];
            string loadout = activeSlot == 0 ? $"[{SlotLabel(0)}]   {SlotLabel(1)}" : $"{SlotLabel(0)}   [{SlotLabel(1)}]";
            GUI.Box(new Rect(safe.xMin + 12 * u, top + 12 * u, 280 * u, 39 * u), loadout + $"    {fps:0} FPS", buttonStyle);
            GUI.Label(new Rect(Screen.width * 0.5f - 16 * u, Screen.height * 0.5f - 16 * u, 32 * u, 32 * u), "+", crosshairStyle);

            if (survival)
                GUI.Box(new Rect(safe.xMin + 12 * u, top + 52 * u, 290 * u, 39 * u), SurvivalStatus(), buttonStyle);
            string context = "";
            int nearby = mounted || falling || aboard ? -1 : NearestWeapon();
            if (aboard) context = "Saltar de la nave";
            else if (mounted) context = "Bajar de la moto";
            else if (falling) context = "Dirige el descenso";
            else if (Vector3.Distance(body.position, parkedBike.position) < 3.1f) context = "Conducir la moto";
            else if (SupplyInRange()) context = "Abrir airdrop";
            else if (nearby >= 0) context = "Recoger " + WeaponNames[nearby];
            if (Time.unscaledTime < feedbackUntil) context = feedback;
            if (context.Length > 0)
                GUI.Box(new Rect(Screen.width * 0.5f - 130 * u, top + 53 * u, 260 * u, 38 * u), context, buttonStyle);

            if (!Application.isMobilePlatform)
            {
                string guide = "WASD mover · E usar · T nave · Q ranura · V operador\nRatón mirar · Alt cámara libre · Z/C inclinar · G gráficos\nClic derecho mira · Clic izquierdo dispara";
                GUI.Box(new Rect(safe.xMin + 12 * u, Screen.height - 88 * u, 510 * u, 76 * u), guide, leftAlignStyle);
                GUI.Box(ButtonRect(Action.Graphics), Profiles[profile], buttonStyle);
                return;
            }

            string[] labels = { "Usar", "Fuego", "Mira", "Cámara", "‹", "›", "Ranura", "Operador", "Nave", Profiles[profile] };
            for (int i = 0; i < Buttons.Length; i++) GUI.Box(ButtonRect(Buttons[i]), labels[i], buttonStyle);
            GUI.Box(new Rect(safe.xMin + 35 * u, Screen.height - safe.yMin - 138 * u, 99 * u, 99 * u), "Mover", buttonStyle);
        }
    }
}
