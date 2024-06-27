constraints host: 'training.semarchy.com' do
  get '.well-known/pki-validation/2C14A3C66F5A15DBC43CB53723524FEE.txt', to: proc { [200, {}, [File.read(Rails.root.join('ssls', 'semarchy.txt'))]] }
end

constraints host: 'app.lifecycle.ac' do
  get '.well-known/pki-validation/79AF622FF2FF592AB7536CF0F390C308.txt', to: proc { [200, {}, [File.read(Rails.root.join('ssls', 'lifecycle.txt'))]] }
end

constraints host: 'formations.lumischool.fr' do
  get '.well-known/pki-validation/B0A57BB07F37AA47BC311C4009332563.txt', to: proc { [200, {}, [File.read(Rails.root.join('ssls', 'lumischool.txt'))]] }
end

constraints host: 'register.leadershipandco.com' do
  get '.well-known/pki-validation/9B9FC9782852CE95B208A295F9D0754B.txt', to: proc { [200, {}, [File.read(Rails.root.join('ssls', 'leadershipandco.txt'))]] }
end
