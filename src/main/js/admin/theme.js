import {header, token} from '../util/csrf.js';
import { extractIdsFromUrl } from '../utils.js';
import Quill from 'quill';
import 'quill/dist/quill.snow.css';

const submitButton = document.querySelector('#saveButton');
const projectId = extractIdsFromUrl(window.location.href, 'project');

const descriptionEditor = new Quill('#quillEditor', {
    theme: 'snow'
});

// Load the initial content from the hidden textarea into Quill
const initialInfo = document.getElementById('infoInput').value;
descriptionEditor.root.innerHTML = initialInfo;

submitButton.addEventListener('click', updateTheme);

async function updateTheme(event) {
    event.preventDefault();

    const name = document.getElementById('nameInput').value;
    const info = descriptionEditor.root.innerHTML; // Get the HTML content from Quill editor

    // Update the hidden textarea with the content of Quill editor
    document.getElementById('infoInput').value = info;

    console.log('updating sub theme to ' + name + ' and its info to ' + info);
    fetch(`/api/themes/${projectId}`, {
        method: 'PATCH',
        headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            [header]: token
        },
        body: JSON.stringify({
            'id': projectId,
            'name': name,
            'information': info
        })
    })
        .then(response => {
            if (response.status === 204) {
                console.log('Theme updated successfully');
                // You can add a success message or redirect here
            } else {
                console.error('Failed to update theme');
            }
        })
        .catch(error => {
            console.error('Error:', error);
        });
}
