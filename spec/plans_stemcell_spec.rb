require 'rspec'
require 'yaml'
require 'bosh/template/test'

describe 'mariadb-blacksmith-plans stemcell' do
  let(:release) { Bosh::Template::Test::ReleaseDir.new(File.join(File.dirname(__FILE__), '..')) }
  let(:job) { release.job('mariadb-blacksmith-plans') }

  def render(plan, props = {})
    text = job.template("plans/#{plan}/manifest.yml").render(props)
    YAML.safe_load(text, aliases: true)
  end

  %w[standalone].each do |plan|
    context "the #{plan} manifest" do
      it 'defaults the stemcell to ubuntu-noble at the latest version' do
        expect(render(plan)['stemcells']).to eq(
          [{ 'alias' => 'default', 'os' => 'ubuntu-noble', 'version' => 'latest' }]
        )
      end

      it 'renders the stemcell OS from a property' do
        stemcell = render(plan, 'stemcell_os' => 'ubuntu-resolute')['stemcells'].first
        expect(stemcell['os']).to eq('ubuntu-resolute')
      end

      it 'renders the stemcell version from a property as a string' do
        stemcell = render(plan, 'stemcell_version' => '0.184')['stemcells'].first
        expect(stemcell['version']).to eq('0.184')
      end
    end
  end
end
