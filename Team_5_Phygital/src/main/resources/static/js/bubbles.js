document.addEventListener("DOMContentLoaded", function() {
    const bubblesContainer = document.querySelector(".bubbles");

    function createBubble() {
        const bubble = document.createElement("div");
        bubble.classList.add("bubble");

        // Set random size
        const size = Math.random() * 60 + 20 + "px";
        bubble.style.width = size;
        bubble.style.height = size;

        // Set random position
        bubble.style.left = Math.random() * 100 + "%";

        // Set random animation duration
        bubble.style.animationDuration = Math.random() * 8 + 5 + "s";

        bubblesContainer.appendChild(bubble);

        // Remove bubble after animation ends
        bubble.addEventListener("animationend", function() {
            bubble.remove();
        });
    }

    // Create bubbles at regular intervals
    setInterval(createBubble, 500);
});
