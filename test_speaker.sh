#!/bin/bash
# Quick speaker test script for Raspberry Pi

SPEAKER_DEV="default"

echo "🔊 Testing speaker: $SPEAKER_DEV"
echo

echo "Test 1: Playing test tone (5 seconds)..."
speaker-test -D $SPEAKER_DEV -c 1 -t sine -f 440 -l 1 &
SPEAKER_PID=$!
sleep 5
kill $SPEAKER_PID 2>/dev/null
echo "✅ Test tone complete"
echo

echo "Test 2: Checking volume levels..."
amixer -c 1 get PCM
echo

echo "Test 3: Playing white noise (3 seconds)..."
speaker-test -D $SPEAKER_DEV -c 1 -t wav -l 1 &
SPEAKER_PID=$!
sleep 3
kill $SPEAKER_PID 2>/dev/null
echo "✅ White noise test complete"
echo

echo "Test 4: Testing with aplay..."
echo "test" | espeak 2>/dev/null | aplay -D $SPEAKER_DEV 2>&1
if [ $? -eq 0 ]; then
    echo "✅ aplay test successful"
else
    echo "⚠️  aplay test had issues (espeak might not be installed)"
fi
echo

echo "✅ Speaker tests complete!"
echo
echo "If you heard sounds, your speaker is working correctly."
echo "Speaker device: $SPEAKER_DEV"

