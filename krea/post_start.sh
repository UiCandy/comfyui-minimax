#!/bin/bash
# Krea Studio — Runpod template bootstrap.
#
# Hooked from the image's /start.sh via /post_start.sh (the template's
# Docker Start Command writes this file then execs /start.sh).
# Installs ComfyUI + comfyui-krea2edit, pulls the whole model set, and
# launches ComfyUI on :8188. Safe to re-run: every download is skipped if
# the file already exists.
exec > /krea_boot.log 2>&1
set -x

WORK=/workspace
COMFY=$WORK/ComfyUI

if [ ! -d "$COMFY" ]; then
  git clone --depth 1 -q https://github.com/comfyanonymous/ComfyUI.git "$COMFY"
fi
cd "$COMFY" || exit 1
pip install --break-system-packages -q -r requirements.txt

mkdir -p custom_nodes models/diffusion_models models/text_encoders models/vae models/loras
[ -d custom_nodes/comfyui-krea2edit ] || \
  git clone --depth 1 -q https://github.com/lbouaraba/comfyui-krea2edit custom_nodes/comfyui-krea2edit

dl()  { [ -s "$2" ] && return 0; curl -sSL --retry 3 -o "$2" "$1" && echo "OK $2" || echo "FAIL $2"; }
civ() { [ -s "$2" ] && return 0
        [ -z "$CIVITAI_TOKEN" ] && { echo "NO CIVITAI_TOKEN skipped $2"; return 1; }
        curl -sSL --retry 3 -H "Authorization: Bearer $CIVITAI_TOKEN" -o "$2" \
          "https://civitai.com/api/download/models/$1" && echo "OK $2" || echo "FAIL $2"; }

# ---------------------------------------------------------------- Hugging Face
H=https://huggingface.co
dl $H/Comfy-Org/Krea-2/resolve/main/diffusion_models/krea2_turbo_fp8_scaled.safetensors models/diffusion_models/krea2_turbo_fp8_scaled.safetensors
dl $H/Comfy-Org/Krea-2/resolve/main/text_encoders/qwen3vl_4b_fp8_scaled.safetensors models/text_encoders/qwen3vl_4b_fp8_scaled.safetensors
dl $H/Comfy-Org/Krea-2/resolve/main/vae/qwen_image_vae.safetensors models/vae/qwen_image_vae.safetensors
dl $H/Comfy-Org/MOSS-Image/resolve/main/diffusion_models/moss_image_base_int8_convrot.safetensors models/diffusion_models/moss_image_base_int8_convrot.safetensors
dl $H/Comfy-Org/MOSS-Image/resolve/main/diffusion_models/moss_image_sft_int8_convrot.safetensors models/diffusion_models/moss_image_sft_int8_convrot.safetensors
dl $H/Comfy-Org/MOSS-Image/resolve/main/text_encoders/qwen3.5_9b_int8_convrot.safetensors models/text_encoders/qwen3.5_9b_int8_convrot.safetensors
dl $H/Comfy-Org/MOSS-Image/resolve/main/vae/flux2-vae.safetensors models/vae/flux2-vae.safetensors
dl $H/Comfy-Org/MOSS-Image/resolve/main/loras/moss_image_edit_lora_rank_64_bf16.safetensors models/loras/moss_image_edit_lora_rank_64_bf16.safetensors
dl $H/conradlocke/krea2-identity-edit/resolve/main/krea2_identity_edit_v1_2.safetensors models/loras/krea2_identity_edit_v1_2.safetensors
dl $H/uzumix/krea2filterbypass3.safetensors/resolve/main/krea2filterbypass3.safetensors models/loras/krea2filterbypass3.safetensors

# ---------------------------------------------------------------- Civitai
civ '3404978?fileId=3296239' models/loras/Krea_2_Yifei_epoch_10.safetensors
civ '3068874?fileId=2947586' models/loras/Detailer-KREA2.safetensors
civ '3513117?fileId=3429158' models/loras/krea2_bimbo_world_v3_15000.safetensors
civ '3491645?fileId=3401287' models/loras/znolanola_moss5b_best.safetensors
civ '3373630?fileId=3262057' models/diffusion_models/Pornmaster_krea2_Turbo_int8_convrot_v4.safetensors
civ '3518775?fileId=3436475' models/loras/bimboBodyBubbleButt_krea2.safetensors
civ '3470232?fileId=3374289' models/loras/Moss-AssSlider-v1.safetensors
civ '3517138?fileId=3434393' models/loras/kera2_Unlocked_V4.safetensors
civ '3520226?fileId=3438258' models/loras/assbitchInstagramBabeThin_v1.safetensors
civ '3519436?fileId=3437339' models/loras/bimboficationLip_krea2.safetensors
civ '3490151?fileId=3399355' models/loras/influencergram_v35.safetensors
civ '3386302?fileId=3275161' models/loras/Miranda_Cho_Krea2_v1_000001250.safetensors
civ '3368974?fileId=3257041' models/loras/BSY-Char042-krea2-bsy042-R32.safetensors
civ '3517788?fileId=3435230' models/loras/rave_influencer_krea2.safetensors
civ '3517865?fileId=3435328' models/loras/rave_influencer_moss.safetensors
civ '3413867?fileId=3306428' models/loras/Capitan01R_Krea2_TextFusion_Refusal_Reduction.safetensors
civ '3480608?fileId=3387122' models/loras/SHEM_Hahaiah_Influencer_Journey_krea2.safetensors
civ '3478287?fileId=3386754' models/diffusion_models/BigLoveKreaLife3_txt2img_fp8mixed.safetensors
civ '3496321?fileId=3407500' models/diffusion_models/FinePorn_V7_FP8.safetensors
civ '3463368?fileId=3384493' models/diffusion_models/minimax_h3_image_pruned_int8_convrot.safetensors
civ '3463368?fileId=3384497' models/text_encoders/qwen3vl_32b_minimax_h3_int8_convrot.safetensors
civ '3463368?fileId=3384496' models/vae/minimax_h3_image_vae_fp16.safetensors
civ '3504708?fileId=3418153' models/loras/H3I_Personnages_E8.safetensors
civ '3499247?fileId=3411314' models/loras/WomanHands_Helper_Minimax_H3_Kyolab_v1.safetensors
civ '3461837?fileId=3364132' models/loras/Ping361.safetensors
civ '3529877?fileId=3450812' models/loras/Ping_H3.safetensors
civ '3531326?fileId=3453210' models/text_encoders/NodeNinoLabs-4B-Roleplay-Heretic-Encoder-v4-fp8.safetensors
civ '3529366?fileId=3450170' models/loras/leahzLatinaInstagramModel_v1.safetensors

# ---------------------------------------------------------------- launch
cd "$COMFY" || exit 1
nohup python3 main.py --listen 0.0.0.0 --port 8188 > /workspace/comfyui.log 2>&1 &
echo "krea: ComfyUI launching on :8188"
