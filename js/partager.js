document.getElementById('partager').addEventListener('click',async function(){
  var url='https://manonsoma.github.io/jetons-poker/',ok=document.getElementById('partage-ok');
  var data={title:'Jetons',text:'Des jetons de poker sur le téléphone pour jouer entre amis, gratuit :',url:url};
  try{
    if(navigator.share){await navigator.share(data);return}
    await navigator.clipboard.writeText(url);ok.textContent='Lien copié, il ne reste plus qu’à le coller dans un message.';
  }catch(e){if(e&&e.name!=='AbortError')ok.textContent='Le lien à partager : '+url}
});
