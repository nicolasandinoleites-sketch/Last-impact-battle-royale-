using System;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;
using UnityEngine.SceneManagement;

namespace LastImpact.UnityPilot
{
    public static class PilotSetup
    {
        private const string Root = "Assets/LastImpact";
        private const string Generated = Root + "/Pilot";
        private const string ScenePath = Generated + "/FrontierPilot.unity";

        [MenuItem("Last Impact/Abrir piloto de Frontier")]
        public static void OpenPilot()
        {
            if (!EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()) return;
            if (File.Exists(ScenePath))
                EditorSceneManager.OpenScene(ScenePath);
            else
                BuildPilot();
        }

        // Also available with -executeMethod LastImpact.UnityPilot.PilotSetup.BuildPilot.
        public static void BuildPilot()
        {
            var modelNames = new[] { "operator", "jetpack", "transport", "hoverbike", "vanguard", "ion", "helix", "nova", "reaper" };
            if (!AssetDatabase.IsValidFolder(Generated))
                AssetDatabase.CreateFolder(Root, "Pilot");

            var renderer = AssetDatabase.LoadAssetAtPath<UniversalRendererData>(Generated + "/ForwardRenderer.asset");
            if (!renderer)
            {
                renderer = ScriptableObject.CreateInstance<UniversalRendererData>();
                AssetDatabase.CreateAsset(renderer, Generated + "/ForwardRenderer.asset");
            }
            var pipeline = AssetDatabase.LoadAssetAtPath<UniversalRenderPipelineAsset>(Generated + "/MobileURP.asset");
            if (!pipeline)
            {
                pipeline = UniversalRenderPipelineAsset.Create(renderer);
                pipeline.msaaSampleCount = 1;
                pipeline.renderScale = 0.8f;
                pipeline.shadowDistance = 35;
                AssetDatabase.CreateAsset(pipeline, Generated + "/MobileURP.asset");
            }
            GraphicsSettings.defaultRenderPipeline = pipeline;
            QualitySettings.renderPipeline = pipeline;
            var models = modelNames.Select(LoadModel).ToArray();

            var material = AssetDatabase.LoadAssetAtPath<Material>(Generated + "/ArenaMaterial.mat");
            if (!material)
            {
                var shader = Shader.Find("Universal Render Pipeline/Lit");
                if (!shader) throw new InvalidOperationException("URP/Lit no está disponible. Revisa Package Manager.");
                material = new Material(shader) { enableInstancing = true };
                AssetDatabase.CreateAsset(material, Generated + "/ArenaMaterial.mat");
            }

            PlayerSettings.productName = "Last Impact - Piloto Unity";
            PlayerSettings.SetApplicationIdentifier(UnityEditor.Build.NamedBuildTarget.Android, "com.lastimpact.unitypilot");
            PlayerSettings.Android.bundleVersionCode = 1;
            PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
            PlayerSettings.colorSpace = ColorSpace.Linear;
            PlayerSettings.SetScriptingBackend(UnityEditor.Build.NamedBuildTarget.Android, ScriptingImplementation.IL2CPP);
            PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64;

            var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            var root = new GameObject("Frontier · piloto");
            var pilot = root.AddComponent<FrontierPilot>();
            pilot.Operator = models[0];
            pilot.Jetpack = models[1];
            pilot.Transport = models[2];
            pilot.Hoverbike = models[3];
            pilot.Weapons = models.Skip(4).ToArray();
            pilot.ArenaMaterial = material;

            var camera = new GameObject("Cámara de juego", typeof(Camera), typeof(AudioListener));
            camera.tag = "MainCamera";
            camera.transform.SetPositionAndRotation(new Vector3(0, 4, -9), Quaternion.Euler(13, 0, 0));
            pilot.View = camera.GetComponent<Camera>();
            pilot.View.clearFlags = CameraClearFlags.SolidColor;
            pilot.View.backgroundColor = new Color(0.32f, 0.46f, 0.59f);
            pilot.View.farClipPlane = 220;

            var sun = new GameObject("Sol", typeof(Light)).GetComponent<Light>();
            sun.type = LightType.Directional;
            sun.shadows = LightShadows.Hard;
            sun.intensity = 1.25f;
            sun.transform.rotation = Quaternion.Euler(43, -35, 0);
            RenderSettings.ambientMode = AmbientMode.Flat;
            RenderSettings.ambientLight = new Color(0.55f, 0.59f, 0.68f);

            EditorSceneManager.SaveScene(scene, ScenePath);
            EditorBuildSettings.scenes = new[] { new EditorBuildSettingsScene(ScenePath, true) };
            AssetDatabase.SaveAssets();
            Debug.Log("LAST IMPACT: 9 modelos GLB únicos importados; 10 entradas con la variante del operador.");
        }

        private static GameObject LoadModel(string name)
        {
            string path = Root + "/Models/" + name + ".glb";
            AssetDatabase.ImportAsset(path, ImportAssetOptions.ForceSynchronousImport | ImportAssetOptions.ForceUpdate);
            var model = AssetDatabase.LoadAssetAtPath<GameObject>(path);
            if (!model || model.GetComponentsInChildren<Renderer>(true).Length == 0)
                throw new InvalidOperationException("glTFast no generó un modelo válido para " + path);
            return model;
        }
    }
}
