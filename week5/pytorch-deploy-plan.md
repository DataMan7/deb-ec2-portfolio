# PyTorch 2.1 Deployment Plan
## Risk Assessment
- 100 GPU nodes, pre-run upgrade
- Risk: CUDA/cuDNN compatibility break
- Mitigation: canary first, then waves
## Rollout
1. gpu-001 (canary): install + smoke test + 10 min monitor
2. Wave 1 (002-010): install + 30 min monitor
3. Wave 2 (remaining): if Wave 1 clean
## Rollback
sudo apt install python3-torch=2.0.0 -y
sudo apt-mark hold python3-torch
