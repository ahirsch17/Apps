# Parla Open-source licenses

## sherpa-onnx

Copyright (c) Xiaomi Corporation and the sherpa-onnx contributors. Licensed under the Apache License 2.0. https://github.com/k2-fsa/sherpa-onnx

sherpa-onnx includes these components under the Apache License 2.0: kaldi-native-fbank, kaldi-native-io, kaldifst, kaldi-decoder, kaldi-hmm-gmm, simple-sentencepiece, and OpenFst (Copyright 2005-2026 Google LLC).

It also includes JSON for Modern C++ by Niels Lohmann (MIT), KISS FFT by Mark Borgerding (BSD 3-Clause), and utf8proc (MIT and Unicode licenses).

## ONNX Runtime

Copyright (c) Microsoft Corporation. Licensed under the MIT License. https://github.com/microsoft/onnxruntime

ONNX Runtime includes third-party components such as ONNX, Protocol Buffers, Abseil, RE2, Eigen, FlatBuffers, GSL and Darts. Their notices are listed in ONNX Runtime third-party notices.

## Supertonic 3

Copyright (c) 2026 Supertone Inc. The model is licensed under the BigScience Open RAIL-M License, and its sample code under the MIT License. https://huggingface.co/Supertone/supertonic-3

Parla downloads the int8 ONNX conversion published by the sherpa-onnx project. Speech from this model is machine generated.

## Piper Mandarin voice

The Mandarin voice is the Piper “chaowen” (zh_CN-chaowen-medium) model from the Piper voices collection. https://huggingface.co/rhasspy/piper-voices

Its training dataset is released under CC0 1.0. https://github.com/OHF-Voice/voice-datasets

It was fine-tuned from a base model trained on the Hi-Fi Multi-Speaker English TTS dataset by NVIDIA Corporation (reader 92, Cori Samuel), licensed under CC BY 4.0. https://www.openslr.org/109/ and https://creativecommons.org/licenses/by/4.0/

Parla adds model metadata to the downloaded file so sherpa-onnx can load it.

The Mandarin pronunciation lexicon is published by the sherpa-onnx project and was produced with g2pW (Apache License 2.0). https://github.com/GitYCC/g2pW

## Fonts and artwork

DM Serif Display. Copyright 2014-2018 Adobe (http://www.adobe.com/), with Reserved Font Name 'Source'. Copyright 2019 Google LLC. Licensed under the SIL Open Font License 1.1. https://github.com/google/fonts/tree/main/ofl/dmserifdisplay

Be Vietnam Pro. Copyright 2021 The Be Vietnam Pro Project Authors (https://github.com/bettergui/BeVietnamPro). Licensed under the SIL Open Font License 1.1.

Korean, Hindi, Mandarin and Russian text uses the system fonts provided by iOS. Icons are SF Symbols. The illustrations and the Parla wordmark were made for Parla.

## Full license texts

- [Apache License 2.0](../Parla/Licenses/Apache-2.0.txt)
- [ONNX Runtime (MIT)](../Parla/Licenses/ONNXRuntime-MIT.txt)
- [ONNX Runtime third-party notices](../Parla/Licenses/ONNXRuntime-ThirdPartyNotices.txt)
- [Supertonic 3 model (Open RAIL-M)](../Parla/Licenses/Supertonic-OpenRAIL-M.txt)
- [Supertonic code (MIT)](../Parla/Licenses/Supertonic-MIT.txt)
- [JSON for Modern C++ (MIT)](../Parla/Licenses/nlohmann-json-MIT.txt)
- [KISS FFT (BSD 3-Clause)](../Parla/Licenses/kissfft-BSD.txt)
- [utf8proc](../Parla/Licenses/utf8proc.txt)
- [DM Serif Display (SIL OFL 1.1)](../Parla/Licenses/DMSerifDisplay-OFL.txt)
- [Be Vietnam Pro (SIL OFL 1.1)](../Parla/Licenses/BeVietnamPro-OFL.txt)
