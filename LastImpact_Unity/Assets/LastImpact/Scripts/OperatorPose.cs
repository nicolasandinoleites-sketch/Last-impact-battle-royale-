using System;
using UnityEngine;

namespace LastImpact.UnityPilot
{
    internal sealed class OperatorPose
    {
        private readonly Joint leftThigh, rightThigh, leftCalf, rightCalf, leftArm, rightArm;

        public OperatorPose(Transform rig)
        {
            Transform[] bones = rig.GetComponentsInChildren<Transform>(true);
            leftThigh = Find("L_Thigh");
            rightThigh = Find("R_Thigh");
            leftCalf = Find("L_Calf");
            rightCalf = Find("R_Calf");
            leftArm = Find("L_Upperarm");
            rightArm = Find("R_Upperarm");

            Joint Find(string name) => new(Array.Find(bones, bone => bone.name == name), rig.right);
        }

        public void Update(float dt, float step, float speed, bool mounted, bool falling, bool aiming)
        {
            float blend = 1 - Mathf.Exp(-16f * dt);
            float stride = Mathf.Sin(step) * (mounted || falling ? 0 : speed * 25);
            float thigh = mounted ? -36 : falling ? 19 : 0;
            float calf = mounted ? 32 : falling ? 23 : 0;
            float arm = mounted ? -52 : falling ? -36 : aiming ? -48 : 0;
            leftThigh.Rotate(thigh + stride, blend);
            rightThigh.Rotate(thigh - stride, blend);
            leftCalf.Rotate(calf + Mathf.Max(0, -stride), blend);
            rightCalf.Rotate(calf + Mathf.Max(0, stride), blend);
            leftArm.Rotate(arm - stride * 0.64f, blend);
            rightArm.Rotate(arm + stride * 0.64f, blend);
        }

        private readonly struct Joint
        {
            private readonly Transform bone;
            private readonly Quaternion rest;
            private readonly Vector3 axis;

            public Joint(Transform bone, Vector3 worldAxis)
            {
                this.bone = bone;
                rest = bone ? bone.localRotation : Quaternion.identity;
                axis = bone ? bone.InverseTransformDirection(worldAxis) : Vector3.right;
            }

            public void Rotate(float angle, float blend)
            {
                if (bone)
                    bone.localRotation = Quaternion.Slerp(bone.localRotation, rest * Quaternion.AngleAxis(angle, axis), blend);
            }
        }
    }
}
