using System;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.Build.Reporting;

namespace LastImpact.UnityPilot
{
    public static class AndroidUpdateBuild
    {
        public static void Run()
        {
            string[] args = Environment.GetCommandLineArgs();
            string output = Read(args, "-customBuildPath");
            string keystore = Read(args, "-androidKeystoreName");
            string password = Read(args, "-androidKeystorePass");
            string alias = Read(args, "-androidKeyaliasName");
            string aliasPassword = Read(args, "-androidKeyaliasPass");
            if (!output.EndsWith(".apk", StringComparison.OrdinalIgnoreCase))
                throw new BuildFailedException("The Android update must be exported as an APK.");

            PilotSetup.BuildPilot();
            PlayerSettings.SetApplicationIdentifier(NamedBuildTarget.Android, "com.lastimpact.game");
            PlayerSettings.productName = "Last Impact";
            PlayerSettings.bundleVersion = "0.8.6";
            PlayerSettings.Android.bundleVersionCode = 62;
            PlayerSettings.Android.useCustomKeystore = true;
            PlayerSettings.Android.keystoreName = keystore;
            PlayerSettings.Android.keystorePass = password;
            PlayerSettings.Android.keyaliasName = alias;
            PlayerSettings.Android.keyaliasPass = aliasPassword;
            EditorUserBuildSettings.buildAppBundle = false;
            Directory.CreateDirectory(Path.GetDirectoryName(Path.GetFullPath(output)));
            var report = BuildPipeline.BuildPlayer(new BuildPlayerOptions
            {
                scenes = EditorBuildSettings.scenes.Where(scene => scene.enabled).Select(scene => scene.path).ToArray(),
                locationPathName = output,
                target = BuildTarget.Android
            });
            if (report.summary.result != BuildResult.Succeeded)
                throw new BuildFailedException("Android build result: " + report.summary.result);
        }

        private static string Read(string[] args, string key)
        {
            int index = Array.IndexOf(args, key);
            if (index < 0 || index + 1 >= args.Length || string.IsNullOrWhiteSpace(args[index + 1]))
                throw new BuildFailedException("Missing build argument " + key);
            return args[index + 1];
        }
    }
}
