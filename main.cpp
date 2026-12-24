#include <fstream>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>

int readSetting(std::ifstream& config, const std::string& key) {
    std::string line;
    while (std::getline(config, line)) {
        const auto separator = line.find('=');
        if (line.substr(0, separator) == key) {
            return std::stoi(line.substr(separator + 1));
        }
    }
    return 0;
}

void log(std::ofstream& file, const std::string& message) {
    file << message << '\n';
}

std::string formatMoney(long long grosze) {
    std::ostringstream text;
    text << grosze / 100 << ',' << std::setw(2) << std::setfill('0') << grosze % 100 << " zł";
    return text.str();
}

int main() {
    std::ifstream orders("orders.csv");
    std::ifstream config("config.txt");
    std::ofstream file("app.log", std::ios::app);
    std::string line;
    long long total = 0;
    int count = 0;
    int vat = readSetting(config, "vat");

    while (std::getline(orders, line)) {
        std::istringstream fields(line);
        std::string id, product, quantity, price;
        std::getline(fields, id, ',');
        std::getline(fields, product, ',');
        std::getline(fields, quantity, ',');
        std::getline(fields, price, ',');

        const long long net = std::stoll(quantity) * std::stoll(price);
        const long long gross = net * (100 + vat) / 100;

        std::cout << "Zamówienie " << id << ": " << product << " x" << quantity
                  << " = " << formatMoney(gross) << '\n';
        log(file, "order " + id + " ok");

        total += gross;
        ++count;
    }

    std::cout << "Zamówień: " << count << ", razem: " << formatMoney(total) << '\n';
    log(file, "done");
}
